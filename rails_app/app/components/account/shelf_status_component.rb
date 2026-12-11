# frozen_string_literal: true

module Account
  # Component that renders the status for a Shelf::Entry.
  class ShelfStatusComponent < ViewComponent::Base
    attr_reader :entry, :variant

    # @param entry [Shelf::Entry]
    # @param variant [Symbol] :sentence for the status in words, :brief for a few words
    def initialize(entry, variant: :sentence)
      @entry = entry
      @variant = variant
    end

    # Entries on the path say what is happening at their step, in green when it is Ready; the rest show their status.
    def call
      step = entry.step
      return tag.span(entry.status) unless step

      sentence = render(Account::ShelfStepsComponent.new(entry, variant: variant))
      return tag.span(sentence, class: 'fi-status--ready') if step == Shelf::Step::READY

      sentence
    end
  end
end
