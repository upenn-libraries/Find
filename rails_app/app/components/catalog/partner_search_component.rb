# frozen_string_literal: true

module Catalog
  # "Widen your search", at the bottom of every results page: sends the query on to BorrowDirect, the partner-library
  # catalog. Without a query the button opens BorrowDirect's search page.
  class PartnerSearchComponent < ViewComponent::Base
    # @param [Blacklight::SearchState] search_state
    def initialize(search_state:)
      @search_state = search_state
    end

    # The query, from the search box or gathered from the advanced search fields
    # @return [String, nil]
    def query
      params = @search_state.params
      @query ||= params[:q].presence || params[:clause]&.values&.pluck(:query)&.compact_blank&.join(' ').presence
    end

    # The partner catalog runs ReShare's VuFind, which takes the query as lookfor
    # @param [String] service key under urls.external_services
    # @return [String]
    def partner_search_url(service)
      url = t("urls.external_services.#{service}")
      return url if query.blank?

      URI.join(url, "/Search/Results?#{URI.encode_www_form(lookfor: query, type: 'AllFields')}").to_s
    end
  end
end
