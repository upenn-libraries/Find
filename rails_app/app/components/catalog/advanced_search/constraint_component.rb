# frozen_string_literal: true

module Catalog
  module AdvancedSearch
    # Extends Blacklight v9.2.1 component for constraints shown on the advanced search form: removing one returns to
    # the form, rather than running a search.
    class ConstraintComponent < Blacklight::ConstraintComponent
      def remove_href
        presenter = facet_item_presenter.facet_item_presenter
        state = helpers.search_state.filter(presenter.facet_config.key).remove(presenter.facet_item)
        helpers.advanced_search_catalog_path(state.params)
      end
    end
  end
end
