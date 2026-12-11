# frozen_string_literal: true

module Shelf
  module Entry
    # Shelf entry for a hold in Alma.
    class IlsHold < Base
      # Alma request statuses mapped to a step on the request path.
      STEPS = {
        'NOT_STARTED' => Step::RECEIVED,
        'IN_PROCESS' => Step::IN_PROGRESS,
        'ON_HOLD_SHELF' => Step::READY,
        'HISTORY' => Step::ENDED
      }.freeze

      def id
        raw_data['request_id']
      end

      def title
        raw_data['title']
      end

      def author
        raw_data['author']
      end

      # Returning mms_id for holds that are represented in the application.
      def mms_id
        return nil if resource_sharing? || boundwith?

        raw_data['mms_id']
      end

      # Shown only for a request status outside STEPS.
      def status
        if on_hold_shelf?
          "#{raw_data['request_status'].humanize} until #{format_date(expiry_date)}"
        else
          I18n.t('account.shelf.kinds.hold')
        end
      end

      # @return [Time]
      def last_updated_at
        Time.zone.parse(raw_data['request_time'])
      end

      def barcode
        raw_data['barcode']
      end

      def on_hold_shelf?
        raw_data['request_status'] == 'ON_HOLD_SHELF'
      end

      # @return [Symbol]
      def kind
        :hold
      end

      # @return [Shelf::Step, nil]
      def step
        STEPS[raw_data['request_status']]
      end

      # @return [Symbol, nil]
      def step_detail
        :from_shelves if raw_data['request_status'] == 'IN_PROCESS'
      end

      # @return [String]
      def system_status
        raw_data['request_status']
      end

      # Last day to pick up an item waiting on the hold shelf.
      #
      # @return [Time, nil]
      def pickup_by_at
        expiry_date if on_hold_shelf?
      end

      # Date request expires
      def expiry_date
        Time.zone.parse(raw_data['expiry_date'])
      end

      # Return pickup location.
      def pickup_location
        raw_data['pickup_location']
      end

      # Alma library code for the pickup location, used to look up hours and directions.
      #
      # @return [String, nil]
      def pickup_library_code
        raw_data['pickup_location_library'].presence
      end

      # Returns true if its a hold created by resource sharing for an item from another library.
      def resource_sharing?
        raw_data.key?('resource_sharing')
      end

      def system
        ILS
      end

      def type
        :hold
      end

      def ils_hold?
        true
      end
    end
  end
end
