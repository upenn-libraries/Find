# frozen_string_literal: true

module Inventory
  module Full
    module Entry
      # Component rendering the full view of an Ecollection entry.
      class EcollectionComponent < ViewComponent::Base
        include EntryDetailVisibility

        attr_reader :entry, :user

        # @param entry [Inventory::Entry]
        # @param user [User, nil] the current user, if logged in; used to decide whether item details are shown
        def initialize(entry:, user: nil)
          @entry = entry
          @user = user
        end
      end
    end
  end
end
