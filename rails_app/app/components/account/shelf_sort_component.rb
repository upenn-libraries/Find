# frozen_string_literal: true

module Account
  # Renders the shelf's sort as the design system's select under a "Sort by" heading, like the catalog's
  # (Catalog::SortComponent). The select applies as soon as it changes, through a form that keeps the current filter.
  # Without JavaScript an Apply button shows.
  class ShelfSortComponent < ViewComponent::Base
    attr_reader :listing

    # @param listing [Shelf::Listing]
    def initialize(listing)
      super()
      @listing = listing
    end

    # Every sort in both orders.
    #
    # @return [Array<Array(String, String)>] each option's label and sort value
    def choices
      @choices ||= Shelf::Service::SORTS.product(Shelf::Service::ORDERS).map do |sort, order|
        [t("account.shelf.refine.sort.options.#{sort}.#{order}"), "#{sort}_#{order}"]
      end
    end

    # @return [String]
    def selected
      "#{listing.sort}_#{listing.order}"
    end

    # @return [Array<String>] the filters in use, which the form keeps
    def filters
      Array(helpers.params[:filters])
    end
  end
end
