# frozen_string_literal: true

module Account
  # Renders the shelf's sort options in the catalog's sort dropdown (Catalog::SortDropdownComponent).
  class ShelfSortComponent < ViewComponent::Base
    attr_reader :listing

    # @param listing [Shelf::Listing]
    def initialize(listing)
      @listing = listing
    end

    # The options are given as links to the shelf, so the dropdown needs no search state to build them from.
    def call
      render(Catalog::SortDropdownComponent.new(param: 'sort', choices: choices, selected: selected, search_state: nil,
                                                id: 'shelf-sort-dropdown', classes: ['fi-sort'])) do |dropdown|
        dropdown.with_options(options)
      end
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

    private

    # @return [Array<Hash>] each choice as a link
    def options
      choices.map { |text, value| { text: text, url: href(value), selected: value == selected } }
    end

    # @param value [String] a sort value
    # @return [String] the shelf sorted that way, keeping the current filter
    def href(value)
      helpers.requests_path(filters: helpers.params[:filters], sort: value)
    end
  end
end
