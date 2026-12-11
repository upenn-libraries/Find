# frozen_string_literal: true

module Shelf
  # Where a request is on the path from received to returned. The numbered steps are the path; ended is a request
  # that left it. Holds walk the whole path; scans stop at ready, since a PDF is never checked out or returned.
  Step = Struct.new(:key, :number) do
    def numbered?
      number.present?
    end
  end

  class Step
    RECEIVED = new(:received, 1).freeze
    IN_PROGRESS = new(:in_progress, 2).freeze
    READY = new(:ready, 3).freeze
    CHECKED_OUT = new(:checked_out, 4).freeze
    RETURNED = new(:returned, 5).freeze
    ENDED = new(:ended, nil).freeze

    # The path a hold takes, and the shorter one a scan takes.
    PATH = [RECEIVED, IN_PROGRESS, READY, CHECKED_OUT, RETURNED].freeze
    SCAN_PATH = PATH.first(3)
  end
end
