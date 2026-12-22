# frozen_string_literal: true

module Inventory
  module Full
    module Entry
      # Component rendering the full view of an Electronic entry.
      class ElectronicComponent < ViewComponent::Base
        include EntryDetailVisibility

        attr_reader :entry, :user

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
      end
    end
  end
end
