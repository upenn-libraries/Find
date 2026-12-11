# frozen_string_literal: true

# Overrides controller from Blacklight v9.2.1 to remove the relevance sort (bookmarks have no query) and to sort by
# the date added to the catalog by default
class BookmarksController < CatalogController
  include Blacklight::Bookmarks

  NEWEST_FIRST = 'added_date_sort desc, title_sort asc'

  configure_blacklight do |config|
    config.sort_fields.delete(SortBuilder.relevance_sort)
    config.sort_fields[NEWEST_FIRST].default = true
  end
end
