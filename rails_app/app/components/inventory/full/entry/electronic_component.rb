# frozen_string_literal: true

module Inventory
  module Full
    module Entry
      # Component rendering the full view of an Electronic entry.
      class ElectronicComponent < ViewComponent::Base
        # Locale keys of the statuses with a description that links to the ILL request form
        LINKED_DESCRIPTIONS = {
          Inventory::Constants::ELEC_UNAVAILABLE => :unavailable,
          Inventory::Constants::CHECK_HOLDINGS => :check_holdings
        }.freeze

        attr_reader :entry

        # @param entry [Inventory::Entry]
        def initialize(entry:)
          @entry = entry
        end

        # Additional details should only be displayed if both and id and a collection_id is present.
        def additional_details?
          entry.id && entry.collection_id
        end

        # Description of the status, linking to the ILL request form when the resource is not available.
        # @return [String, nil]
        def status_description
          key = LINKED_DESCRIPTIONS[entry.status]
          return entry.human_readable_status_description unless key

          t("alma.availability.electronic.#{key}.description_html", url: helpers.ill_new_request_path)
        end
      end
    end
  end
end
