# frozen_string_literal: true

module Catalog
  # Replaces the icons in Blacklight v9.2.1's BookmarkIconComponent with the bookmark and bookmark-check icons from
  # the Untitled UI line set, to match our other icons. bl-bookmark.css shows one or the other and colors the check.
  # Each path sets its own fill because Blacklight's CSS sets a fill on the svg.
  class BookmarkIconComponent < Blacklight::Icons::IconComponent
    self.svg = <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
           stroke-linecap="round" stroke-linejoin="round" class="bookmark-checked">
        <path fill="none" d="M19 21V7.8c0-1.6802 0-2.5202-.327-3.162a3 3 0 0 0-1.311-1.311C16.7202 3 15.8802 3 14.2 3H9.8c-1.6802 0-2.5202 0-3.162.327a3 3 0 0 0-1.311 1.311C5 5.2798 5 6.1198 5 7.8V21l7-4z"/><path fill="none" d="m9 10.5 2 2L15.5 8" class="fi-bookmark__check"/>
      </svg>
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
           stroke-linecap="round" stroke-linejoin="round" class="bookmark-unchecked">
        <path fill="none" d="M5 7.8c0-1.6802 0-2.5202.327-3.162a3 3 0 0 1 1.311-1.311C7.2798 3 8.1198 3 9.8 3h4.4c1.6802 0 2.5202 0 3.162.327a3 3 0 0 1 1.311 1.311C19 5.2798 19 6.1198 19 7.8V21l-7-4-7 4z"/>
      </svg>
    SVG
  end
end
