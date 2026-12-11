# frozen_string_literal: true

module Fulfillment
  # Deliverable component logic
  class DeliverableComponent < ViewComponent::Base
    attr_accessor :options, :preselected_option

    delegate :item, :user, to: :options

    # @param options_set [OptionsSet]
    def initialize(options_set:)
      @options = options_set
      @preselected_option = determine_preselected_option
    end

    # Returns true if the request accepts a comment field.
    # @return [Boolean]
    def commentable?
      options.inquiry.any?(Fulfillment::Options::Deliverable::ILL_PICKUP,
                           Fulfillment::Options::Deliverable::PICKUP,
                           Fulfillment::Options::Deliverable::MAIL,
                           Fulfillment::Options::Deliverable::OFFICE,
                           Fulfillment::Options::Deliverable::DOCDEL)
    end

    # Helper to determine if an option should be preselected. See #determine_preselected_option for logic.
    # @param delivery_option [Symbol]
    # @return [Boolean]
    def preselect?(delivery_option)
      return true if options&.one?

      delivery_option == preselected_option
    end

    # Generate class name for a given option, which must follow the naming convention corresponding to the constant's
    # symbol value.
    # @param option [Symbol]
    # @return [Class] corresponding view component class
    def component_class_for(option:)
      raise ArgumentError unless Options::Deliverable.all.include? option

      "Fulfillment::Choices::#{option.to_s.camelize}Component".safe_constantize
    end

    # Generates the submit button for the given delivery type. All of these place a hold, so use the hold icon.
    # @param delivery_type [Symbol]
    # @return [ActiveSupport::SafeBuffer]
    def submit_button_for(delivery_type)
      button_tag type: 'submit', class: 'd-none pl-button pl-button--success',
                 data: { request_options_target: "#{delivery_type}Button", turbo_frame: '_top' } do
        safe_join([t(delivery_type, scope: 'requests.form.buttons'), kind_icon(:hold)], ' ')
      end
    end

    # Generates the electronic delivery link (scan request)
    # @return [ActiveSupport::SafeBuffer]
    def electronic_delivery_link
      link_to ill_new_request_path(**item.scan_params),
              class: 'd-none pl-button pl-button--success', target: '_blank', rel: :noopener,
              data: { request_options_target: 'electronicButton', turbo_frame: '_top' } do
        safe_join([t('requests.form.buttons.scan'), kind_icon(:scan)], ' ')
      end
    end

    private

    # The icon used on the shelf for this kind of request
    # @param kind [Symbol] :hold or :scan
    # @return [ActiveSupport::SafeBuffer]
    def kind_icon(kind)
      helpers.untitled_icon(t("account.shelf.kind_icons.#{kind}"), css_class: 'fi-icon--trailing')
    end

    def determine_preselected_option
      return Options::Deliverable::DOCDEL if options.inquiry.docdel?

      # Office delivery is disabled without an office address
      return Options::Deliverable::OFFICE if options.inquiry.office? && user.office_delivery_address.present?

      nil
    end
  end
end
