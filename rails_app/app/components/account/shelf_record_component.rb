# frozen_string_literal: true

module Account
  # On a catalog record page, a note when the person already has this record on their shelf, so they don't request
  # it again. Renders an empty frame when they don't.
  class ShelfRecordComponent < ViewComponent::Base
    attr_reader :entries, :mms_id

    # @param entries [Array<Shelf::Entry::Base>]
    # @param mms_id [String]
    def initialize(entries:, mms_id:)
      @entries = entries
      @mms_id = mms_id
    end

    def frame_id
      "shelf_record_#{mms_id}"
    end

    # A loan is something they've borrowed; holds and scans are requests.
    #
    # @return [String]
    def message
      key = entries.all?(&:ils_loan?) ? 'borrowed' : 'requested'
      t("account.shelf.record.#{key}")
    end

    # The entry itself when there's one, otherwise the shelf.
    #
    # @return [String]
    def link_path
      return requests_path unless entries.one?

      entry = entries.first
      request_path(entry.system, entry.type, entry.id)
    end
  end
end
