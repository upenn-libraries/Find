# frozen_string_literal: true

module Catalog
  # Local component copied from Blacklight v9.2.1 to:
  # - accommodate range search fields
  # - attach AdvancedSearchForm Stimulus controller
  # - match "q" parameter to keyword search clause
  # - show filters carried over from the results page as the same removable pills as on results
  class AdvancedSearchFormComponent < Blacklight::AdvancedSearchFormComponent
    # Overrides method from Blacklight v9.2.1 to style the select
    # @return [ActiveSupport::SafeBuffer]
    def default_operator_menu
      options_with_labels = %i[must should].index_by { |op| t(op, scope: 'blacklight.advanced_search.op') }
      label_tag(:op, t('blacklight.advanced_search.op.label'), class: 'visually-hidden') +
        select_tag(:op, options_for_select(options_with_labels, params[:op]),
                   class: 'form-select fi-advanced__operator')
    end

    private

    # Overrides method from Blacklight v9.2.1 to render the filters carried over from the results page as removable
    # constraints, as on the results page, in place of plain text
    def initialize_constraints
      params = helpers.search_state.params_for_search.except(:clause, :page, :f_inclusive, :q, :search_field, :op,
                                                             :index, :sort)
      context = helpers.search_state.reset(params)
      return unless context.filters.any?

      with_constraint do
        render(Catalog::ConstraintsComponent.new(search_state: context, render_headers: false, id: nil,
                                                 start_over_component: nil, edit_search: false,
                                                 show_all_constraint: false,
                                                 facet_constraint_component: Catalog::AdvancedSearch::ConstraintComponent))
      end
    end

    def initialize_search_field_controls
      search_fields.values.each.with_index do |field, i|
        with_search_field_control do
          render(Catalog::AdvancedSearch::SearchFieldComponent.new(field: field,
                                                                   query: query_for_search_clause(field.key),
                                                                   index: i))
        end
      end
    end

    def query_for_search_clause(key)
      field = (@params[:clause] || {}).values.find { |value| value['field'].to_s == key.to_s }

      query = field&.dig('query')

      return query.presence || @q if key == 'all_fields_advanced'

      query
    end
  end
end
