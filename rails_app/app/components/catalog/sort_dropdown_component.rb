# frozen_string_literal: true

module Catalog
  # Extends Blacklight v9.2.1 component to put the selected option in sentence case on the button: "Sort by relevance",
  # not "Sort by Relevance". The options in the menu keep their capital.
  class SortDropdownComponent < Blacklight::System::DropdownComponent
    # @return [String]
    def button_label
      field = label_for_value(@selected).to_s.sub(/\A\p{Upper}/, &:downcase)
      t(:button_label_html, default: :label_html, scope: "blacklight.search.#{@param}", @interpolation => field)
    end
  end
end
