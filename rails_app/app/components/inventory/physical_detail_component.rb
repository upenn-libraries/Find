# frozen_string_literal: true

module Inventory
  # Component for rendering physical (holding) detail information (holdings statements and notes)
  class PhysicalDetailComponent < ViewComponent::Base
    attr_accessor :holding
    attr_reader :coverage

    delegate :statements, to: :holding

    # @param holding [Inventory::Holding]
    # @param coverage [String, nil] holdings summary from the availability data, shown when the holding record has
    #   no statements
    def initialize(holding:, coverage: nil)
      @holding = holding
      @coverage = coverage
    end

    # @return [Array<String>]
    def notes
      Array(holding.notes).compact_blank
    end

    def formatted_notes
      sanitize(notes.join(' '))
    end
  end
end
