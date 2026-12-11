# frozen_string_literal: true

module Account
  # Component that renders a Shelf::Entry on a show page. This component renders all the details about a Shelf::Entry.
  class ShelfEntryComponent < ViewComponent::Base
    include IconHelper

    # Units an age is counted in, largest first, with their length in days.
    AGE_UNITS = { years: 365, months: 30, weeks: 7, days: 1 }.freeze

    attr_reader :entry

    # @param entry [Shelf::Entry]
    def initialize(entry)
      @entry = entry
    end

    # @return [Boolean] whether this is a hold the person can cancel; partner libraries' holds are not
    def cancellable?
      entry.ils_hold? && !entry.resource_sharing?
    end

    # @return [Boolean] whether this is a transaction that can be taken off the shelf
    def removable?
      entry.ill_transaction? && entry.removable?
    end

    # @return [String] what the entry's date is: when it was requested, borrowed or last renewed
    def date_label
      key = if entry.kind != :loan
              :requested
            elsif entry.renewed?
              :renewed
            else
              :borrowed
            end
      t("account.shelf.dates.#{key}")
    end

    # Where a loan can be returned: a link to the list of libraries. Not shown for loans from partner libraries.
    #
    # @return [String, nil]
    def return_to
      return unless entry.ils_loan? && !entry.resource_sharing?

      t('account.shelf.detail.return_to_html', url: t('urls.help.libraries'))
    end

    # @return [String] how long ago the entry's date was, in whole days, weeks, months or years
    def date_age
      return t("account.shelf.ago.#{days_ago < 1 ? 'today' : 'yesterday'}") if days_ago <= 1

      unit, length = AGE_UNITS.find { |_unit, days| days_ago >= days }
      t("account.shelf.ago.#{unit}", count: days_ago / length)
    end

    # @return [String, nil] human readable size of the pdf scan
    def pdf_size
      bytes = entry.pdf_size
      return if bytes.blank?

      number_to_human_size(bytes, prefix: :si)
    end

    private

    # @return [Integer] whole days since the entry's date
    def days_ago
      (Date.current - entry.last_updated_at.in_time_zone.to_date).to_i
    end
  end
end
