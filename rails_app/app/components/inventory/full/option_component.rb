# frozen_string_literal: true

module Inventory
  module Full
    # Renders an inventory entry as a details element: a summary with its location and status, opening to the entry's
    # details and its action (request, log in or view online).
    class OptionComponent < ViewComponent::Base
      attr_reader :entry, :user, :open

      delegate :physical?, :description, :coverage_statement, to: :entry

      # @param entry [Inventory::Entry]
      # @param user [User, nil] current user
      # @param open [Boolean] render the details open
      def initialize(entry:, open:, user: nil)
        @entry = entry
        @user = user
        @open = open
      end

      # The location of a physical entry, with offsite storage (LIBRA) spelled out, or the description of an online
      # entry.
      # @return [String]
      def heading
        return description unless physical?

        name = entry.human_readable_location
        return t('inventory.location_modifiers.offsite', location: name) if entry.location.policy.libra?

        name
      end

      # Details shown after the status: call number and holdings (or number of copies) for a physical entry, coverage
      # for an online entry.
      # @return [String, nil]
      def detail_line
        coverage = coverage_statement.presence
        parts = physical? ? [description.presence, coverage || helpers.copies_label(entry)] : [coverage]
        parts.compact.join(' · ').presence
      end

      # Classes to use in rendering the inventory entry element
      # @return [Array<String>]
      def classes
        ['pl-details', 'fi-inventory__option', availability_class]
      end

      # The component for the entry's type
      # @return [ViewComponent::Base]
      def entry_component
        "Inventory::Full::Entry::#{entry.class.name.demodulize}Component".constantize.new(entry: entry)
      end

      # @return [Inventory::Full::Entry::ActionComponent]
      def action_component
        Inventory::Full::Entry::ActionComponent.new(entry: entry, user: user)
      end

      private

      # Physical and electronic statuses differ in case
      # @return [String]
      def availability_class
        case entry.status.to_s.downcase
        when Inventory::Constants::AVAILABLE
          'fi-inventory__availability--easy'
        when Inventory::Constants::UNAVAILABLE, Inventory::Constants::ELEC_UNAVAILABLE.downcase
          'fi-inventory__availability--difficult'
        else
          'fi-inventory__availability'
        end
      end
    end
  end
end
