# frozen_string_literal: true

module Inventory
  module Full
    # Renders all inventory entries for the record show page as a design system accordion. The selected entry, or
    # else the first, is open on load.
    class OptionsComponent < ViewComponent::Base
      include Turbo::FramesHelper

      delegate :count, :complete?, to: :@inventory

      # @param inventory [Inventory::List::Response] inventory response
      # @param selected_id [String] entry id for selected entry
      # @param user [User, nil] current user
      # @param notice [String, nil] content shown between the heading and the entries
      def initialize(inventory:, selected_id:, user: nil, notice: nil)
        @inventory = inventory
        @selected_id = selected_id
        @user = user
        @notice = notice
      end

      # Is a passed-in entry currently selected? Used to open its details
      # @param entry [Inventory::Entry]
      # @return [Boolean]
      def open?(entry)
        if @selected_id.blank?
          entry == @inventory.first
        else
          @selected_id == entry.id
        end
      end
    end
  end
end
