# frozen_string_literal: true

module Account
  # Renders the shelf's one filter, the kind of entry, with Blacklight's facet components, so it looks and behaves
  # like a catalog facet. Kinds combine: choosing a second kind shows both.
  class ShelfListingFiltersComponent < ViewComponent::Base
    include IconHelper

    # What Blacklight::Facets::FieldComponent asks of a facet field.
    Field = Struct.new(:key, :label, :active, keyword_init: true) do
      alias_method :active?, :active

      def collapsed?
        false
      end

      def modal_path
        nil
      end
    end

    # What Blacklight::Facets::ItemComponent asks of a facet value.
    Item = Struct.new(:label, :hits, :href, :selected, keyword_init: true) do
      alias_method :selected?, :selected
    end

    attr_reader :listing

    # @param listing [Shelf::Listing]
    def initialize(listing)
      @listing = listing
    end

    delegate :selected_filters, to: :listing

    # @return [Field]
    def field
      Field.new(key: 'shelf-kind', label: t('account.shelf.filters.kind'), active: selected_filters.any?)
    end

    # One value per kind. Its link adds the kind to the filter, or removes it when it is already chosen.
    #
    # @return [Array<Item>]
    def items
      Shelf::Service::FILTERS.map do |filter|
        selected = selected_filters.include?(filter)
        Item.new(label: label(filter), hits: listing.counts[filter], selected: selected,
                 href: path_for(selected ? selected_filters - [filter] : selected_filters + [filter]))
      end
    end

    private

    # @param filter [Symbol] :loans, :holds or :scans
    # @return [ActiveSupport::SafeBuffer] the label with that kind's icon
    def label(filter)
      kind = filter.to_s.singularize
      safe_join([untitled_icon(t("account.shelf.kind_icons.#{kind}")), t("account.shelf.filters.#{filter}")], ' ')
    end

    # @param filters [Array<Symbol>]
    # @return [String] the shelf narrowed to those kinds, keeping the current sort
    def path_for(filters)
      helpers.requests_path(filters: filters.presence, sort: helpers.params[:sort])
    end
  end
end
