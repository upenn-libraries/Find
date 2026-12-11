# frozen_string_literal: true

module Fulfillment
  # Renders options available to users when an item is "available", but located at an external library or only available
  # by visiting the library in-person.
  class UndeliverableComponent < ViewComponent::Base
    attr_accessor :options
    attr_reader :single_item

    delegate :item, :unavailable?, :restricted?, to: :options

    # @param options_set [Fulfillment::OptionsSet]
    # @param single_item [Boolean] the item is the only one in its holding. Its reference or on-site restriction is
    #   then already shown as the holding's status, so it is not repeated.
    def initialize(options_set:, single_item:)
      @options = options_set
      @single_item = single_item
    end

    # @return [ActiveSupport::SafeBuffer]
    def aeon_request_link
      link_to Settings.aeon.requesting_url + item.aeon_params.to_query,
              class: 'pl-button pl-button--success', data: { turbo_frame: '_top' } do
        safe_join([t('requests.form.buttons.aeon'), leaving_icon], ' ')
      end
    end

    # @return [ActiveSupport::SafeBuffer]
    def hsp_link
      link_to t('urls.requesting_info.hsp_appointment'),
              class: 'pl-button pl-button--success', target: '_blank', rel: 'noopener' do
        safe_join([t('requests.form.buttons.hsp'), leaving_icon], ' ')
      end
    end

    private

    # @return [ActiveSupport::SafeBuffer]
    def leaving_icon
      helpers.untitled_icon(:link_external, css_class: 'fi-icon--leaving')
    end
  end
end
