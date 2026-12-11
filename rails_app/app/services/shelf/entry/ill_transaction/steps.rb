# frozen_string_literal: true

module Shelf
  module Entry
    class IllTransaction
      # Illiad statuses mapped to steps on the request path.
      module Steps
        # For physical items. Other "Awaiting ... Processing" queues count as received.
        LOAN = {
          'Awaiting Request Processing' => Step::RECEIVED,
          'Request Sent' => Step::IN_PROGRESS,
          'Awaiting Lending Library Response' => Step::IN_PROGRESS,
          'In Transit to Pickup Location' => Step::IN_PROGRESS,
          'Item Shipped' => Step::IN_PROGRESS,
          'Customer Notified via E-Mail' => Step::READY,
          Status::CHECKED_OUT => Step::CHECKED_OUT,
          'Awaiting Renewal OK Processing' => Step::CHECKED_OUT,
          Status::FINISHED => Step::RETURNED,
          Status::CANCELLED => Step::ENDED,
          'Awaiting Unfilled Processing' => Step::ENDED
        }.freeze
        # For scans, which stop at ready.
        SCAN = {
          'Awaiting Request Processing' => Step::RECEIVED,
          'Awaiting Copyright Clearance' => Step::RECEIVED,
          'Request Sent' => Step::IN_PROGRESS,
          'Awaiting Lending Library Response' => Step::IN_PROGRESS,
          Status::DELIVERED_TO_WEB => Step::READY,
          Status::CANCELLED => Step::ENDED,
          'Awaiting Unfilled Processing' => Step::ENDED
        }.freeze
        # What is happening within a step, where the step alone doesn't say.
        DETAILS = {
          'Request Sent' => :asked_library,
          'Awaiting Lending Library Response' => :asked_library,
          'In Transit to Pickup Location' => :on_its_way,
          'Item Shipped' => :on_its_way,
          Status::CANCELLED => :cancelled,
          'Awaiting Unfilled Processing' => :unfilled
        }.freeze
      end
    end
  end
end
