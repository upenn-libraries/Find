# frozen_string_literal: true

module Fulfillment
  # Renders a message in place of the request form when Alma returns no items or holdings for a record.
  class NoHoldingComponent < ViewComponent::Base
    include Turbo::FramesHelper

    def call
      turbo_frame_tag('form_frame') do
        tag.p(t('requests.form.no_holding_html', ask_url: t('urls.help.ask')),
              class: 'pl-callout pl-margin-t-m pl-margin-b-0')
      end
    end
  end
end
