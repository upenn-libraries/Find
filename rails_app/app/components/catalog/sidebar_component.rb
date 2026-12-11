# frozen_string_literal: true

module Catalog
  # Extends Blacklight v9.2.1 component to render the sort dropdown above the facets.
  class SidebarComponent < Blacklight::Search::SidebarComponent
    # @param context [Symbol] :sidebar or :offcanvas. The page renders the sidebar in both, so the sort dropdown's id
    #   needs to differ between them.
    def initialize(context: :sidebar, **)
      super(**)
      @context = context
    end

    # The sort dropdown, built as Blacklight's catalog/_sort_widget partial builds it.
    # @return [Catalog::SortComponent]
    def sort_component
      choices = helpers.active_sort_fields.map { |key, config| [helpers.sort_field_label(config.key), key] }
      Catalog::SortComponent.new(choices: choices, search_state: helpers.search_state,
                                 selected: helpers.current_sort_field&.key,
                                 id: "sort-dropdown-#{@context}", classes: ['fi-sort'])
    end
  end
end
