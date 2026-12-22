# frozen_string_literal: true

module Inventory
  module Full
    module Entry
      # Component rendering the full view of an Electronic entry.
      class ElectronicComponent < ViewComponent::Base
        attr_reader :entry

        # @param entry [Inventory::Entry]
        # @param user [User]
        def initialize(entry:, user: nil)
          @entry = entry
          @user = user
        end

        # Additional details should only be displayed if an id and a collection_id is present
        # @return [Boolean]
        def additional_details?
          entry.id && entry.collection_id
        end

        # Additional details should only be displayed if the app is configured to render the details given the user's
        # login state.
        # @return [Boolean]
        def user_check?
          !Settings.alma.api.public_use.show_page_item_detail && @user.present?
        end
      end
    end
  end
end
