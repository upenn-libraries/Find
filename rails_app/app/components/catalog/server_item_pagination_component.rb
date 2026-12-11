# frozen_string_literal: true

module Catalog
  # Extends Blacklight v9.2.1 component to be able to customize template, and to render Previous on the first result
  # and Next on the last as a disabled link (no href, aria-disabled) rather than plain text.
  class ServerItemPaginationComponent < Blacklight::SearchContext::ServerItemPaginationComponent
    def link_to_previous_document(previous_document = nil, classes: 'previous', **link_opts)
      return super if previous_document || @search_context[:prev]

      unavailable(classes, link_opts)
    end

    def link_to_next_document(next_document = nil, classes: 'next', **link_opts)
      return super if next_document || @search_context[:next]

      unavailable(classes, link_opts)
    end

    private

    # @return [ActiveSupport::SafeBuffer]
    def unavailable(classes, link_opts)
      tag.a(class: [classes, 'fi-button--unavailable'], role: 'link', 'aria-disabled': 'true', **link_opts)
    end
  end
end
