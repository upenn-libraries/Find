# frozen_string_literal: true

module Catalog
  # Extends Blacklight v9.2.1 component to render the sort select above the facets.
  class SidebarComponent < Blacklight::Search::SidebarComponent
    # @param context [Symbol] :sidebar or :offcanvas. The page renders the sidebar in both, so the sort dropdown's id
    #   needs to differ between them.
    def initialize(context: :sidebar, **)
      super(**)
      @context = context
    end

    # The sort select, with the choices Blacklight's catalog/_sort_widget partial builds.
    # @return [Catalog::SortComponent]
    def sort_component
      choices = helpers.active_sort_fields.map { |key, config| [helpers.sort_field_label(config.key), key] }
      Catalog::SortComponent.new(choices: choices, search_state: helpers.search_state,
                                 selected: helpers.current_sort_field&.key, id: "sort-#{@context}")
    end

    # The group of facets, headed "Filter by" in small caps like the sort above it. A named group keeps its own title.
    # @param groupname [String, nil]
    # @return [Blacklight::Response::FacetGroupComponent]
    def group_component(groupname)
      title = groupname.nil? ? t('blacklight.search.facets.heading') : nil
      group_component_class.new(id: groupname, title: title, header_classes: 'pl-caps pl-margin-0')
    end
  end
end
