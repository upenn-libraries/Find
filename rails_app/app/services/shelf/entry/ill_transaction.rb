# frozen_string_literal: true

module Shelf
  module Entry
    # Shelf entry for a transaction/request in Illiad.
    class IllTransaction < Base
      include Pdf

      module Status
        FINISHED = 'Request Finished'
        CANCELLED = 'Cancelled by ILL Staff'
        CHECKED_OUT = 'Checked Out to Customer'
        DELIVERED_TO_WEB = 'Delivered to Web'
      end

      module Type
        ARTICLE = 'Article'
        LOAN = 'Loan'
      end

      # BorrowDirect system id
      BD_SYSTEM_ID = 'Reshare:upennbd'

      # How long an ended request stays on the shelf after it is cancelled or its download window closes.
      ENDED_GRACE = 2.weeks

      attr_reader :request, :display_statuses

      delegate :id, :request_type, :date, :data, to: :request
      delegate :status, to: :request, prefix: true

      # @param [Illiad::Request] request
      # @param [Illiad:DisplayStatus::Set] display_statuses
      def initialize(request, display_statuses)
        @request = request
        @display_statuses = display_statuses
      end

      def title
        if loan?
          data[:LoanTitle]
        elsif scan?
          [data[:PhotoJournalTitle], data[:PhotoArticleTitle]].compact_blank.join(' · ').presence || data[:LoanTitle]
        end
      end

      def author
        data[:LoanAuthor] || data[:PhotoArticleAuthor]
      end

      # Illiad transaction don't have the MMS ID of an item because in most cases we do not own it.
      def mms_id
        nil
      end

      def status
        # BorrowDirect requests are marked as finished in Illiad as soon as the request is shipped by BorrowDirect
        # Partners. Therefore to provide a more accurate status to users we are overriding the status provided by
        # Illiad to be more descriptive.
        if borrow_direct_shipped?
          'Shipped by BorrowDirect Partner'
        else
          display_statuses.display_for(request_status)
        end
      end

      # A request for an article is a scan; a request for a physical item is a hold.
      #
      # @return [Symbol]
      def kind
        scan? ? :scan : :hold
      end

      # @return [Array<Shelf::Step>]
      def path
        scan? ? Step::SCAN_PATH : Step::PATH
      end

      # Step on the request path.
      #
      # @return [Shelf::Step, nil]
      def step
        return Step::IN_PROGRESS if borrow_direct_shipped?
        return Step::ENDED if expired?

        steps = scan? ? Steps::SCAN : Steps::LOAN
        steps[request_status] || (Step::RECEIVED if request_status.to_s.end_with?('Processing'))
      end

      # @return [Symbol, nil]
      def step_detail
        return :on_its_way if borrow_direct_shipped?
        return :expired if expired?
        return :mailed if books_by_mail? && Steps::LOAN[request_status] == Step::READY

        Steps::DETAILS[request_status]
      end

      # Find writes the chosen pickup location into ItemInfo1 when it places a pickup request, as the name the
      # form showed. Mail and office requests put a flag there instead, so they have no pickup location.
      #
      # @return [String, nil]
      def pickup_location
        location = data[:ItemInfo1]
        return if books_by_mail? || location.blank?

        pickup_setting&.first.to_s.presence || location
      end

      # @return [String, nil]
      def pickup_library_code
        pickup_setting&.last&.dig(:ils)
      end

      # @return [String]
      def system_status
        request_status
      end

      # The settings entry whose ILL name matches ItemInfo1: [display name, { ils:, ill: }].
      #
      # @return [Array, nil]
      def pickup_setting
        @pickup_setting ||= Settings.locations.pickup.to_h.find { |_name, codes| data[:ItemInfo1].in?(codes.values) }
      end

      # @return [Time]
      def last_updated_at
        date
      end

      def borrow_direct_identifier
        return unless borrow_direct_shipped?

        data[:ILLNumber]
      end

      # BorrowDirect marks a request finished once the partner library ships it.
      def borrow_direct_shipped?
        request_status == Status::FINISHED && data[:SystemID] == BD_SYSTEM_ID
      end

      # A transaction can be taken off the shelf once there is nothing more to wait for: the PDF has arrived, or
      # the request has ended.
      #
      # @return [Boolean]
      def removable?
        pdf_available? || step == Step::ENDED
      end

      def system
        ILL
      end

      def type
        :transaction
      end

      def ill_transaction?
        true
      end

      # @return [Boolean]
      def loan?
        (request_type == Type::LOAN) && (request_status != Status::DELIVERED_TO_WEB)
      end

      # Some scan requests never get toggled to "Article" status but do get the published to web status
      # @return [Boolean]
      def scan?
        (request_type == Type::ARTICLE) ||
          (request_type == Type::LOAN && request_status == Status::DELIVERED_TO_WEB)
      end

      # @return [Boolean]
      def books_by_mail?
        data[:ItemInfo1] == Fulfillment::Endpoint::Illiad::BOOKS_BY_MAIL
      end
    end
  end
end
