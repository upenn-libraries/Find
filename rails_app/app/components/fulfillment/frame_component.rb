# frozen_string_literal: true

module Fulfillment
  # Lazy-loaded frame for retrieving fulfillment options.
  class FrameComponent < ViewComponent::Base
    include Turbo::FramesHelper

    attr_reader :form_params, :button_label, :items

    # @param form_params [Hash] parameters passed to the fulfillment form
    # @param button_label [String, nil] label for a disabled button to show while loading, in place of the form
    #   skeleton, when the form is known to load as a single button
    # @param items [Integer, String, nil] number of items in the holding, if known. With more than one, the skeleton
    #   of the item select is shown while loading.
    def initialize(form_params:, button_label: nil, items: nil)
      @form_params = form_params
      @button_label = button_label
      @items = items
    end

    # @return [Boolean]
    def button_only?
      button_label.present?
    end

    # @return [Boolean]
    def item_select?
      items.to_i > 1
    end
  end
end
