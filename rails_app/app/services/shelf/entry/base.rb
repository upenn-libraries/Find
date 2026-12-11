# frozen_string_literal: true

module Shelf
  module Entry
    # Abstract class that all Shelf entry classes inherit from. Establishes API that subclasses should adhere to.
    class Base
      ILL = :ill
      ILS = :ils

      attr_reader :raw_data

      def initialize(raw_data)
        @raw_data = raw_data
      end

      # Identifier for the transaction, request or hold.
      def id
        raise NotImplementedError
      end

      # Title to best describe the object.
      def title
        raise NotImplementedError
      end

      # Author/Creator of the object.
      def author
        raise NotImplementedError
      end

      # Identifier for the object.
      def mms_id
        raise NotImplementedError
      end

      # Status of the loan/transaction/request.
      def status
        raise NotImplementedError
      end

      # What this is in the reader's words: :loan, :hold or :scan.
      #
      # @return [Symbol]
      def kind
        raise NotImplementedError
      end

      # The shelf filter that keeps this entry: its kind, in the plural.
      #
      # @return [Symbol] :loans, :holds or :scans
      def filter
        kind.to_s.pluralize.to_sym
      end

      # The steps this kind of entry walks through.
      #
      # @return [Array<Shelf::Step>]
      def path
        Step::PATH
      end

      # Where a request is on the path from received to ready. Nil for entries that are not on the path.
      #
      # @return [Shelf::Step, nil]
      def step
        nil
      end

      # What is happening within the current step, as a key for a sentence. Nil when the step says enough.
      #
      # @return [Symbol, nil]
      def step_detail
        nil
      end

      # Raw status from the system of record, for staff looking closer. Nil when not applicable.
      #
      # @return [String, nil]
      def system_status
        nil
      end

      # Date of last update for this request. Used for sorting.
      def last_updated_at
        raise NotImplementedError
      end

      # System entry is found in.
      #
      # @return [Symbol]
      def system
        raise NotImplementedError
      end

      # Type of entry within System.
      def type
        raise NotImplementedError
      end

      # Where a hold will be collected, as the person chose on the request form. Nil for anything not collected.
      #
      # @return [String, nil]
      def pickup_location
        nil
      end

      # Alma library code for the pickup location, for hours and directions. Nil when unknown.
      #
      # @return [String, nil]
      def pickup_library_code
        nil
      end

      # Not all types will have a due date - to support sorting use nil by default
      # @return [nil]
      def due_date
        nil
      end

      # Method to format date to user-friendly string. Does not include time.
      #
      # @param [Time] date
      # @return [String]
      def format_date(date)
        date.in_time_zone.strftime('%m/%d/%y')
      end

      # Based on the title, determines if work is a boundwith.
      # Note: This will identify most, but not all boundwiths records because some boundwith records represent
      #       the first bound item as the host record.
      #
      # @return [Boolean]
      def boundwith?
        title.starts_with?(PennMARC::Title::HOST_BIB_TITLE)
      end

      def ils_loan?
        false
      end

      def ils_hold?
        false
      end

      def ill_transaction?
        false
      end
    end
  end
end
