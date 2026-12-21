# frozen_string_literal: true

module Inventory
  # Component that renders a set of Inventory entries for use filling-in a Turbo Frame.
  class BriefComponent < ViewComponent::Base
    attr_reader :document, :entries

    # @param document [SolrDocument]
    # @param user [User]
    def initialize(document:, user:)
      @document = document
      @entries = document.brief_inventory(logged_in: user.present?)
    end
  end
end
