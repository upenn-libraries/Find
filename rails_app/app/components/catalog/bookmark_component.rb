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
      in_menu? ? 'fi-bookmark dropdown-item' : 'fi-bookmark btn btn-light'
    end

    # @return [Hash]
    def button_data
      data = { bookmark_target: 'button' }
      return data if in_menu?

      data.merge(controller: 'tooltip',
                 bs_title: t(bookmarked? ? 'present' : 'absent', scope: 'blacklight.search.bookmarks'))
    end
  end
end
