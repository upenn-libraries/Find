# frozen_string_literal: true

module Inventory
  module Brief
    # Component that displays a records availability information.
    class EntryComponent < ViewComponent::Base
      attr_accessor :entry

      delegate :href, :physical?, to: :entry

      # @param entry [Inventory::Entry]
      def initialize(entry:)
        @entry = entry
      end

      # @return [Boolean]
      def available?
        entry.status == Inventory::Constants::AVAILABLE
      end

      # Fields of the one-line summary, in display order. Blank values are dropped.
      # @return [Array<Hash>] each with :key (used as a CSS modifier) and :value
      def summary_fields
        fields_for_entry.reject { |field| field[:value].blank? }
      end

      # Public note of an electronic entry, shown in a tooltip.
      # @return [String, nil] sanitized HTML
      def note_content
        entry.public_note.presence
      end

      # Classes to use in rendering the inventory entry element
      # @return [Array<String>]
      def classes
        ['fi-option', ('fi-option--available' if available? || !physical?)].compact
      end

      private

      # @return [Array<Hash>]
      def fields_for_entry
        return physical_fields if entry.physical?
        return resource_link_fields if entry.resource_link?

        electronic_fields
      end

      # @return [Array<Hash>]
      def physical_fields
        [
          { key: :status,      value: entry.human_readable_status },
          { key: :location,    value: physical_location_value },
          { key: :call_number, value: entry.description }
        ]
      end

      # @return [Array<Hash>]
      def resource_link_fields
        [
          { key: :status,      value: entry.human_readable_status },
          { key: :description, value: entry.description }
        ]
      end

      # @return [Array<Hash>]
      def electronic_fields
        [
          { key: :status,     value: entry.human_readable_status },
          { key: :coverage,   value: entry.coverage_statement },
          { key: :collection, value: entry.description }
        ]
      end

      # Location name, with offsite storage (LIBRA) spelled out.
      # @return [String, nil]
      def physical_location_value
        location = entry.human_readable_location
        return location unless location.present? && entry.location.policy.libra?

        I18n.t('inventory.location_modifiers.offsite', location: location)
      end
    end
  end
end
