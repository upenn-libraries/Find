# frozen_string_literal: true

module Catalog
  # Extends Blacklight v9.2.1 component to render the sort as the design system's select under a "Sort by" heading, at
  # the top of the sidebar (Catalog::SidebarComponent), in place of Blacklight's dropdown of links. The select applies
  # as soon as it changes, through a form that carries the rest of the search. Without JavaScript an Apply button shows.
  class SortComponent < Blacklight::Response::SortComponent
    # @return [String] the id of the heading, which names the select
    def heading_id
      "#{@id}-heading"
    end

    # The search as it stands, without the sort and the page, as the form's hidden fields: changing the sort keeps the
    # query and filters and starts from the first page, as Blacklight's links do.
    #
    # @return [Array<Array(String, String)>] each field's name and value
    def hidden_fields
      params = @search_state.params_for_search.to_h.with_indifferent_access.except(:sort, :page)
      Rack::Utils.build_nested_query(params).split('&').map do |pair|
        pair.split('=', 2).map { |part| CGI.unescape(part) }
      end
    end
  end
end
