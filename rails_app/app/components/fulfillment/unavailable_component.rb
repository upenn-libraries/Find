# frozen_string_literal: true

module Fulfillment
  # Renders the reason, if known, that a user has no options to request an item, with a next step.
  class UnavailableComponent < ViewComponent::Base
    attr_accessor :options

    delegate :item, :user, :empty_reason, to: :options

    # @param [Fulfillment::OptionsSet] options_set
    def initialize(options_set:)
      @options = options_set
    end

    # @return [String]
    def message
      return t('requests.form.options.none.info') unless empty_reason

      t("requests.form.options.none.#{empty_reason}_html", ask_url: t('urls.help.ask'),
                                                           worldcat_url: t('urls.external_services.worldcat'))
    end
  end
end
