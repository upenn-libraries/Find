# frozen_string_literal: true

module Account
  # Renders a date the person has to act by, with how many days are left: a due date, a pick-up-by date or the
  # last day a scan can be downloaded. The note warns once the date has passed.
  class ShelfDeadlineComponent < ViewComponent::Base
    attr_reader :time, :action

    # @param time [Time, nil]
    # @param action [Symbol] what the person has to do by the date: :return, :pick_up or :download
    def initialize(time, action: :return)
      @time = time
      @action = action
    end

    def render?
      time.present?
    end

    def call
      safe_join([date, tag.span(note, class: ['fi-deadline', { 'fi-deadline--danger': days_left.negative? }])], ' ')
    end

    # @return [String]
    def date
      time.in_time_zone.strftime('%m/%d/%y')
    end

    # @return [Integer] whole days from today, negative once the date has passed
    def days_left
      (time.in_time_zone.to_date - Date.current).to_i
    end

    # @return [String]
    def note
      if days_left.negative?
        t("account.shelf.deadline.#{action}.passed", count: -days_left)
      elsif days_left.zero?
        t("account.shelf.deadline.#{action}.today")
      elsif days_left == 1
        t("account.shelf.deadline.#{action}.tomorrow")
      else
        t("account.shelf.deadline.#{action}.days_left", count: days_left)
      end
    end
  end
end
