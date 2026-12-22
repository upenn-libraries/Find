# frozen_string_literal: true

module Inventory
  module Full
    module Entry
      # Component rendering the full view of a Resource Link entry.
      class ResourceLinkComponent < ViewComponent::Base
        attr_reader :entry

        # @param entry [Inventory::Entry]
        # @param user [User, nil]
        def initialize(entry:, user: nil)
          @entry = entry
          @user = user
        end
      end
    end
  end
end
