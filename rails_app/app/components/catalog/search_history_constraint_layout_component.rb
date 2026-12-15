# frozen_string_literal: true

module Catalog
  # Inherits from Blacklight::ConstraintLayoutComponent v9.2.1 to show a search's constraints in the search history:
  # the design system's applied filter, as plain text with nothing to remove
  class SearchHistoryConstraintLayoutComponent < Blacklight::ConstraintLayoutComponent
    def call
      label = tag.span(@label, class: 'pl-applied-filter__name')
      value = tag.span(@value, class: 'pl-applied-filter__value', title: strip_tags(@value))

      tag.span(class: 'pl-applied-filter fi-applied-filter--fixed') do
        tag.span(safe_join([label, value].compact, ' '), class: 'pl-applied-filter__text')
      end
    end
  end
end
