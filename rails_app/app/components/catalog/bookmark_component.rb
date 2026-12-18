# frozen_string_literal: true

module Catalog
  # Extends Blacklight v9.2.1 component to render the bookmark as a toggle button, with a custom template
  class BookmarkComponent < Blacklight::Document::BookmarkComponent
    # @param variant [Symbol] :button, or :menu_item for the record's tools menu, with a visible label and no tooltip
    def initialize(variant: :button, **)
      super(**)
      @variant = variant
    end

    # @return [Boolean]
    def in_menu?
      @variant == :menu_item
    end

    private

    # @return [String]
    def button_classes
      in_menu? ? 'fi-bookmark dropdown-item' : 'fi-bookmark btn btn-light pl-tooltip'
    end

    # The tooltip shows the button's label, so the button variant is named by aria-label. The menu item has a visible
    # label instead.
    # @return [Hash]
    def button_aria
      aria = { pressed: bookmarked? }
      in_menu? ? aria : aria.merge(label: t('blacklight.search.bookmarks.absent'))
    end
  end
end
