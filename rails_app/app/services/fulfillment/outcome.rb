# frozen_string_literal: true

module Fulfillment
  # Response object for submission outcomes via any endpoint
  class Outcome
    # Locale key (under turnaround) for the expected turnaround of each delivery option
    TURNAROUND_KEYS = {
      Options::Deliverable::PICKUP => :pickup,
      Options::Deliverable::ILL_PICKUP => :partner_loan,
      Options::Deliverable::MAIL => :mail,
      Options::Deliverable::OFFICE => :office,
      Options::Deliverable::ELECTRONIC => :scan
    }.freeze

    attr_reader :request, :confirmation_number, :errors, :item_desc, :fulfillment_desc

    delegate :delivery, :description, to: :request

    # @param request [Request] request as submitted
    # @param confirmation_number [String, nil] confirmation number if request was successful
    # @param errors [Array] error messages if the submission encountered problems
    def initialize(request:, confirmation_number: nil, errors: [])
      @request = request
      if errors.any?
        @state = :failed
        @errors = errors
      else
        @state = :success
        @item_desc = [request.params.title, request.params.author].compact.join(' - ')
        @fulfillment_desc = fulfillment_description
        @confirmation_number = confirmation_number
      end
    end

    # @return [String (frozen), nil]
    def error_message
      @errors&.to_sentence
    end

    # The kind of shelf entry the request results in.
    # @return [Symbol] :scan or :hold
    def kind
      request.scan? || request.docdel? ? :scan : :hold
    end

    # @return [Boolean]
    def success?
      @state == :success
    end

    # @return [Boolean]
    def failed?
      @state == :failed
    end

    # @return [Boolean]
    def pickup?
      request.delivery.in?([Options::Deliverable::PICKUP, Options::Deliverable::ILL_PICKUP])
    end

    # Locale key (under fulfillment.outcome.flash) and interpolation values for the message shown after a
    # successful submission.
    # @return [Array(Symbol, Hash)]
    def notice
      return [:docdel, {}] if request.docdel?
      return [:scan, { turnaround: I18n.t('turnaround.scan') }] if kind == :scan
      return [:hold_delivery, {}] unless pickup?

      [:hold, { email: request.patron.email, location: human_readable_pickup_location }]
    end

    # Get a nice location from our Settings based off of the system location regardless of the request type
    # @return [String]
    def human_readable_pickup_location
      Settings.locations.pickup.to_h.find { |_k, v| request.pickup_location.in? v.values }
              &.first.to_s.presence || request.pickup_location
    end

    private

    def fulfillment_description
      case request.delivery
      when Options::Deliverable::PICKUP, Options::Deliverable::ILL_PICKUP
        I18n.t('fulfillment.outcome.email.pickup', pickup_location: human_readable_pickup_location,
                                                   turnaround: turnaround, hold_shelf: I18n.t('turnaround.hold_shelf'))
      when Options::Deliverable::DOCDEL
        I18n.t('fulfillment.outcome.email.docdel', docdel_email: Settings.fulfillment.docdel.email)
      else
        I18n.t(request.delivery, scope: 'fulfillment.outcome.email', turnaround: turnaround)
      end
    end

    # @return [String, nil]
    def turnaround
      key = TURNAROUND_KEYS[request.delivery]
      I18n.t("turnaround.#{key}") if key
    end
  end
end
