# frozen_string_literal: true

module Inventory
  class List
    module Entry
      class Physical
        # Translating Alma statuses for physical holdings to a user-friendly status label and description. For all three
        # statuses ("available", "check_holdings", and "unavailable") we provide a more specific status label and
        # description based on location. For example, material at one Penn location can only be accessed by request
        # even though Alma reports it as "Available". This class adjusts the terminology used when labeling
        # availability so that it displays appropriate guidance for the holding's location.
        #
        # The holding's first item, when given, refines the status further: an unavailable item can be checked out
        # (with a due date) or missing, and the policy of a holding's only item (reserve, reference, in-house, not
        # loanable) can restrict how it is used.
        class Status
          # Status keys for the Alma process types of an item that is on loan or cannot be found
          PROCESS_TYPE_KEYS = { 'LOAN' => :checked_out, 'MISSING' => :missing, 'LOST_LOAN' => :missing }.freeze
          # Status keys for the item policies (named as in Settings.fulfillment.policies) that prevent delivery
          POLICY_KEYS = { reserve: :reserve, reference: :reference, non_circ: :in_house, in_house: :in_house }.freeze

          attr_accessor :status, :location
          attr_reader :item, :single_item

          # @param status [String]
          # @param location [Inventory::Location]
          # @param item [Alma::BibItem, nil] the holding's first item, when known
          # @param single_item [Boolean] the item is the holding's only item, so its policy applies to the holding
          def initialize(status:, location:, single_item:, item: nil)
            @status = status
            @location = location
            @item = item
            @single_item = single_item
          end

          # Return user-friendly status.
          #
          # @return [String]
          def label
            if i18n_namespace.blank?
              status&.capitalize
            else
              I18n.t(:label, scope: i18n_namespace)
            end
          end

          # Return user-friendly status description.
          #
          # @return [String, NilClass]
          def description
            return if i18n_namespace.blank?

            key = checked_out? && due_date ? :description_due : :description
            I18n.t(key, scope: i18n_namespace, date: (formatted_due_date if due_date), library: location.library_name)
          end

          # The most specific status key, for example :circulates, :offsite, :checked_out or :reserve.
          #
          # @return [Symbol, nil]
          def key
            status_keys&.last
          end

          # @return [Boolean]
          def checked_out?
            key == :checked_out
          end

          # The holding's only item is on course reserve.
          #
          # @return [Boolean]
          def reserve?
            policy_key == :reserve
          end

          # The holding's only item must be used in the library: reference, non-circulating, in-house use or not
          # loanable.
          #
          # @return [Boolean]
          def in_person_only?
            policy_key.in?(%i[reference in_house])
          end

          private

          # Return complete namespace/scope for I18n translation.
          #
          # @return [Array<Symbol>]
          def i18n_namespace
            return [] if status_keys.blank?

            %i[alma availability physical].concat(status_keys)
          end

          # Return keys used to look up detailed status in locales.
          #
          # @return [Array<Symbol>]
          def status_keys
            @status_keys ||= case status
                             when Constants::AVAILABLE then [Constants::AVAILABLE_KEY, available_key]
                             when Constants::CHECK_HOLDINGS then [Constants::CHECK_HOLDINGS_KEY,
                                                                  policy.check_holdings_status_key]
                             when Constants::UNAVAILABLE then [Constants::UNAVAILABLE_KEY, unavailable_key].compact
                             end
          end

          # Return a refined available status key, because some things Alma reports as available are available only
          # under some restrictions we want to make explicit in our status display. Order of the logic here matters, so
          # that items at LIBRA that require an Aeon Request are properly handled, for example.
          # @return [Symbol]
          def refined_available_key
            if location.aeon?
              :appointment
            elsif location.offsite?
              :offsite
            elsif location.archives? || location.hsp?
              :unrequestable
            else
              :circulates
            end
          end

          # The item's policy refines an available status only when the location's status is circulating or offsite.
          #
          # @return [Symbol]
          def available_key
            key = restricted_key(policy.available_status_key)
            return key unless key.in?(%i[circulates offsite])

            policy_key || key
          end

          # In order of precedence: the location's own unavailable status, the reserve policy of the only item, then
          # the process type of the first item. Other process types (in transit, on the hold shelf, requested) have
          # no key and use the general unavailable status.
          #
          # @return [Symbol, nil]
          def unavailable_key
            location_key = policy.unavailable_status_key
            return restricted_key(location_key) if location_key
            return :reserve if reserve?

            PROCESS_TYPE_KEYS[process_type]
          end

          # The University Archives and the Historical Society of Pennsylvania share an unrequestable status key but
          # have different statuses.
          #
          # @return [Symbol, nil]
          def restricted_key(key)
            key == :unrequestable && policy.hsp? ? :hsp : key
          end

          # The status key for the policy of the holding's only item, when that policy prevents delivery. An
          # available item that is not loanable is treated as in-house use, as Fulfillment::OptionsSet does.
          #
          # @return [Symbol, nil]
          def policy_key
            fulfillment = Settings.fulfillment
            policy_name = fulfillment.policies.to_h.key(item_policy)
            return POLICY_KEYS[policy_name] if policy_name

            :in_house if item_policy == fulfillment.due_date_policy.not_loanable && status == Constants::AVAILABLE
          end

          # Alma policy value of the holding's only item, falling back to its due date policy.
          #
          # @return [String, nil]
          def item_policy
            return unless single_item && item

            item_data = item.item_data
            policy_value = item_data.dig('policy', 'value')
            return policy_value if policy_value.in?(Settings.fulfillment.policies.to_h.values)

            item_data['due_date_policy'].presence || policy_value
          end

          # Alma process type of the first item (LOAN, MISSING, TRANSIT...), nil when the item is in place.
          #
          # @return [String, nil]
          def process_type
            item&.process_type.presence
          end

          # Due date of the first item, when on loan.
          #
          # @return [Time, nil]
          def due_date
            raw = item&.item_data&.dig('due_date')
            Time.zone.parse(raw) if raw.present?
          rescue ArgumentError
            nil
          end

          # @return [String]
          def formatted_due_date
            due_date.in_time_zone.strftime('%m/%d/%y')
          end

          # @return [Inventory::LocationPolicy]
          def policy
            @policy ||= location.policy
          end
        end
      end
    end
  end
end
