# frozen_string_literal: true

module Catalog
  # Extends Blacklight v9.2.1 component to use our dropdown, which words its button in sentence case.
  class SortComponent < Blacklight::Response::SortComponent
    def dropdown_class
      Catalog::SortDropdownComponent
    end
  end
end
