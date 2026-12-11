# frozen_string_literal: true

module Account
  # Renders each filter applied to the shelf as a constraint pill, in the bar the catalog shows above search results.
  class ShelfConstraintsComponent < ViewComponent::Base
    attr_reader :listing

    # @param listing [Shelf::Listing]
    def initialize(listing)
      @listing = listing
    end

    delegate :selected_filters, to: :listing

    # @return [Boolean] whether a filter is applied
    def render?
      selected_filters.any?
    end

    # One pill per kind chosen, each removable on its own.
    #
    # @return [Array<Blacklight::ConstraintLayoutComponent>]
    def constraints
      selected_filters.map do |filter|
        Blacklight::ConstraintLayoutComponent.new(label: t('account.shelf.filters.kind'),
                                                  value: t("account.shelf.filters.#{filter}"),
                                                  remove_path: remove_href(filter), classes: %w[filter mx-1])
      end
    end

    private

    # @param filter [Symbol]
    # @return [String] the shelf without that kind, keeping the others and the current sort
    def remove_href(filter)
      helpers.requests_path(filters: (selected_filters - [filter]).presence, sort: helpers.params[:sort])
    end
  end
end
