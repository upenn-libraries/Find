# frozen_string_literal: true

module Fulfillment
  # Renders the available options - or lack thereof - for physical holdings
  class OptionsComponent < ViewComponent::Base
    include Turbo::FramesHelper

    attr_accessor :options
    attr_reader :single_item

    delegate :user, :item, :deliverable?, :restricted?, to: :options

    # @param options_set [Fulfillment::OptionsSet]
    # @param single_item [Boolean] the item is the only one in its holding
    def initialize(options_set:, single_item:)
      @options = options_set
      @single_item = single_item
    end
  end
end
