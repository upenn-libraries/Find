# frozen_string_literal: true

module Catalog
  # Extends Blacklight v9.2.1 component to render the sort as the design system's select under a "Sort by" heading, at
  # the top of the sidebar (Catalog::SidebarComponent), in place of Blacklight's dropdown of links. The select applies
  # as soon as it changes, through a form that carries the rest of the search. Without JavaScript an Apply button shows.
  class SortComponent < Blacklight::Response::SortComponent
    # @return [String] where the form goes: the bookmarks page sorts itself, and everything else is a catalog search
    def form_path
      helpers.controller_name == 'bookmarks' ? helpers.bookmarks_path : helpers.search_action_path
    end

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
      URI.decode_www_form(Rack::Utils.build_nested_query(params))
    end
  end
end
