# frozen_string_literal: true

module Inventory
  module Full
    module Entry
      # Shared logic for deciding whether entry details are visible to the current user.
      # Including classes must respond to +user+.
      module EntryDetailVisibility
        # Whether to display entry details (such as public notes). Details are shown to everyone when
        # +Settings.alma.api.public_use.show_page_item_detail+ is true; otherwise only to logged-in users.
        # @return [Boolean]
        def show_entry_details?
          Settings.alma.api.public_use.show_page_item_detail || user.present?
        end
      end
    end
  end
end
