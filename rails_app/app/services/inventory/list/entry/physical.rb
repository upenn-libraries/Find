# frozen_string_literal: true

module Inventory
  class List
    module Entry
      # Physical holding class
      class Physical < Base
        # Call number in Alma availability data for a holding without one
        NO_CALL_NUMBER = '-'

        # @return [String, nil]
        def status
          return Constants::UNAVAILABLE if only_item_requested?

          data[:availability]
        end

        # User-friendly display value for inventory entry status
        # @return [String, nil]
        def human_readable_status
          refined_status.label
        end

        # User-friendly display value for inventory entry status description - a more detailed description of
        # what the status indicates
        # @return [String, nil]
        def human_readable_status_description
          if status_key == :circulates && description.blank?
            I18n.t('alma.availability.physical.available.circulates.description_no_call_number')
          else
            refined_status.description
          end
        end

        delegate :key, to: :refined_status, prefix: :status
        delegate :reserve?, :in_person_only?, to: :refined_status

        # @return [String, nil]
        def policy
          return if first_item.nil?

          first_item.item_data.dig('policy', 'desc')
        end

        # @return [String, nil]
        def description
          [data[:call_number]].without(NO_CALL_NUMBER).first.presence
        end

        # @return [String, nil]
        def format
          return if first_item.nil?

          first_item.item_data.dig('physical_material_type', 'desc')
        end

        # @return [String, nil]
        def coverage_statement
          data[:holding_info]
        end

        # @return [nil]
        def public_note
          nil
        end

        # @return [String, nil]
        def id
          data[:holding_id]
        end

        # @return [String, nil]
        def href
          # Items in a temporary location don't return a holding ID in the availability response.
          return Rails.application.routes.url_helpers.solr_document_path(mms_id) if id.blank?

          Rails.application.routes.url_helpers.solr_document_path(mms_id, hld_id: id)
        end

        # @return [String, nil]
        def human_readable_location
          # Passing call number and type to get any location overrides that might be present.
          location.name(call_number: data[:call_number], call_number_type: data[:call_number_type])
        end

        # @return [Inventory::Location]
        def location
          @location ||= Inventory::Location.new(
            location_code: data[:location_code], location_name: data[:location],
            library_code: data[:library_code], library_name: data[:library]
          )
        end

        # Returns host record mms id, if physical holding is a boundwith.
        def host_record_id
          data[:host_record_id]
        end

        # Number of items for this physical holding.
        #
        # @return [String, nil]
        def count
          data[:total_items]
        end

        # Number of those items that are available.
        #
        # @return [Integer]
        def available_count
          count.to_i - data[:non_available_items].to_i
        end

        def physical?
          true
        end

        private

        # Check if the first item is requested - this is implemented for a specific condition:
        # The AVA tag changes to Unavailable only after the item has been pulled from the
        # shelf and scanned, which could be several hours.
        #
        # @return [Boolean] if the first item has been requested
        def only_item_requested?
          return false unless count.to_i == 1 && first_item.present?

          first_item.item_data.fetch('requested', false)
        end

        def loaned_via_resource_sharing?
          !location_policy.resource_sharing_library?
        end

        # @return [Inventory::LocationPolicy]
        def location_policy
          @location_policy ||= location.policy
        end

        # User-friendly availability status. The first item is only looked up (an Alma API call) when the status
        # depends on it: when the holding is unavailable or has a single item.
        #
        # @return [Inventory::List::Entry::Physical::Status]
        def refined_status
          @refined_status ||= begin
            single_item = count.to_i == 1
            item = first_item if single_item || status == Constants::UNAVAILABLE
            Status.new(status: status, location: location, item: item, single_item: single_item)
          end
        end

        def first_item
          @first_item ||= find_first_item
        end

        def find_first_item(**options)
          default_options = { holding_id: id, expand: 'due_date,due_date_policy', limit: 1 }
          resp = Alma::BibItem.find(mms_id, default_options.merge(options))
          resp.items.first
        rescue StandardError => e
          Honeybadger.notify(e)
          nil
        end
      end
    end
  end
end
