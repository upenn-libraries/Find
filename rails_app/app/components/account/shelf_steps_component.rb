# frozen_string_literal: true

module Account
  # Renders where a request is on the path from received to returned. Renders nothing for entries not on the path.
  class ShelfStepsComponent < ViewComponent::Base
    attr_reader :entry, :variant

    VARIANTS = %i[full sentence brief].freeze

    # @param entry [Shelf::Entry]
    # @param variant [Symbol] :full for the indicator, :sentence for the status in words, :brief for the status in a
    #   few words
    def initialize(entry, variant: :full)
      raise ArgumentError, "unknown variant #{variant}" unless VARIANTS.include?(variant)

      @entry = entry
      @variant = variant
    end

    # An ended request has left the path, so there are no steps to show; the sentence and brief variants still say
    # where it ended up.
    def render?
      return false if entry.step.blank?

      variant != :full || current != Shelf::Step::ENDED
    end

    # @return [Array<Shelf::Step>] the steps for this kind of entry: five for a hold, three for a scan
    def steps
      entry.path
    end

    # @return [Shelf::Step]
    def current
      entry.step
    end

    # @return [String] complete, current or upcoming
    def state(step)
      return 'complete' if current.numbered? && step.number < current.number
      return 'current' if step == current

      'upcoming'
    end

    # @return [Boolean] whether the step is complete or current, and so gets a check in place of its number
    def reached?(step)
      state(step) != 'upcoming'
    end

    # @return [Array<String>]
    def step_classes(step)
      ['fi-stepper__step', "fi-stepper__step--#{state(step)}",
       ('fi-stepper__step--ready' if step == current && step == Shelf::Step::READY)].compact
    end

    # @return [String]
    def label(step)
      t("account.shelf.steps.#{step.key}")
    end

    # @return [String] one sentence saying what is happening: the entry's own detail when it has one, otherwise what
    #   the step means
    def description
      detail = entry.step_detail
      detail ? t("account.shelf.steps.detail.#{detail}") : step_description
    end

    private

    # What the step means for this kind of entry, then for its system, then in general. A ready hold names where it
    # waits; without a location it gets the plain sentence.
    #
    # @return [String]
    def step_description
      return t('account.shelf.steps.description.default.ready') if ready_without_details?

      key = current.key
      t("account.shelf.steps.description.#{entry.kind}.#{key}",
        default: [:"account.shelf.steps.description.#{entry.system}.#{key}",
                  :"account.shelf.steps.description.default.#{key}"],
        turnaround: turnaround, **ready_details)
    end

    # @return [String] how long this kind of request usually takes
    def turnaround
      key = if entry.kind == :scan then :scan
            elsif entry.ils_hold? then :pickup
            else :partner_loan
            end
      t("turnaround.#{key}")
    end

    # @return [Boolean]
    def ready_hold?
      current == Shelf::Step::READY && entry.kind == :hold
    end

    # @return [Hash] the pickup location, when known
    def ready_details
      return {} unless ready_hold?

      { location: entry.pickup_location.presence }.compact
    end

    # @return [Boolean]
    def ready_without_details?
      ready_hold? && ready_details.empty?
    end
  end
end
