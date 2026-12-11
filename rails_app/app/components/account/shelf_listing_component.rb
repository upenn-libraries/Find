# frozen_string_literal: true

module Account
  # Component that renders a Shelf::Listing containing many entries.
  class ShelfListingComponent < ViewComponent::Base
    # @param listing [Shelf::Listing]
    def initialize(listing)
      @listing = listing
    end

    # @return [String] the kinds the listing is narrowed to, in a sentence: "holds or scans"
    def selected_kinds
      @listing.selected_filters.map { |filter| t("account.shelf.filters.#{filter}").downcase }
              .to_sentence(two_words_connector: ' or ', last_word_connector: ', or ')
    end
  end
end
