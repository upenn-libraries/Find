# frozen_string_literal: true

module AdditionalResults
  module Sources
    # Renders additional search results from the Summon API (Articles+)
    class SummonComponent < ViewComponent::Base
      include AdditionalResults::SourceHelper

      delegate :documents, to: :search

      attr_reader :search

      # @param query [String] the search term
      def initialize(query:, **options)
        @query = query
        @classes = Array.wrap(options[:class])&.join(' ')
        @search = Articles::Search.new(query_term: query)
      end

      # @return [String] the URL linking to the results of the search on Articles+
      def summon_url
        Articles::Search.summon_url(query: @search.query_string)
      end

      # The number of results, abbreviated: "847", "1.2K", "12K", "51M"
      # @return [String]
      def approximate_count
        count = search.record_count.to_i
        return count.to_s if count < 1000

        helpers.number_to_human(count, precision: 2, format: '%n%u', units: { thousand: 'K', million: 'M' })
      end

      # Authors, the publication title in italics, and the year
      # @param doc [Articles::Document] the document object
      # @return [ActiveSupport::SafeBuffer, nil]
      def info(doc)
        title = doc.publication_title.presence
        parts = [doc.authors&.list.presence, (tag.em(title) if title), doc.publication_year.presence].compact
        safe_join(parts, ', ') if parts.any?
      end
    end
  end
end
