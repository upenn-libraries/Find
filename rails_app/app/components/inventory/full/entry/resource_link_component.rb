# frozen_string_literal: true

module Inventory
  module Full
    module Entry
      # Component rendering the full view of a Resource Link entry.
      class ResourceLinkComponent < ViewComponent::Base
        attr_reader :entry

        # @param entry [Inventory::Entry]
        # @param user [User]
        def initialize(entry:, user: nil)
          @entry = entry
          @user = user
        end

        # Additional details should only be displayed if the app is configured to render the details given the user's
        # login state.
        # @return [Boolean]
        def user_check?
          Settings.alma.api.public_use.show_page_item_detail && @user.present?
        end
      end
    end
  end
end
