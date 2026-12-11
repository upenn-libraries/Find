# frozen_string_literal: true

module Inventory
  module Full
    module Entry
      # Component rendering the full view of a Physical entry.
      class PhysicalComponent < ViewComponent::Base
        attr_reader :entry

        # @param entry [Inventory::Entry]
        def initialize(entry:)
          @entry = entry
        end

        # Links for planning a visit to the University Archives, which cannot be requested.
        # @return [String, nil]
        def access_note
          return unless entry.location.policy.archives?

          t('requests.form.options.archives.info_html', visit_url: t('urls.requesting_info.archives_visit'),
                                                        contact_url: t('urls.requesting_info.archives_contact'))
        end
      end
    end
  end
end
