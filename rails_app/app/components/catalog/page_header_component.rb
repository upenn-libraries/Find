# frozen_string_literal: true

module Catalog
  # Extends Blacklight v9.2.1 component to render only the search context, in a custom template
  class PageHeaderComponent < Blacklight::Document::PageHeaderComponent
    # Blacklight shows "Back to results" on any record while the session holds a search. Show it only on the record
    # the search led to, the same check its previous and next links use.
    # @return [Boolean]
    def render?
      search_session.present? && search_session['document_id'] == document.id && parts.any?
    end

    # @return [Array<String>] the rendered search context components that have content
    def parts
      @parts ||= [applied_params_component, pagination_component].compact
                                                                 .map { |component| render(component) }
                                                                 .select(&:present?)
    end
  end
end
