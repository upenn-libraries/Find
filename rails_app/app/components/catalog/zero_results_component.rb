# frozen_string_literal: true

module Catalog
  # Render guidance and alternate routes for zero-results queries
  class ZeroResultsComponent < ViewComponent::Base
    # @param [Blacklight::SearchState] search_state has params, BL config, filters, good stuff
    def initialize(search_state:)
      @search_state = search_state
    end

    # The current search's constraints, with the edit and start over buttons, as shown above results
    # @return [ViewComponent::Base]
    def constraints
      component = helpers.blacklight_config.view_config(helpers.document_index_view_type).constraints_component
      component.new(search_state: @search_state, start_over_component: Catalog::StartOverButtonComponent,
                    edit_search: true)
    end
  end
end
