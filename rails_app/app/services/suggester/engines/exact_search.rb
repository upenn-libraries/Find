# frozen_string_literal: true

module Suggester
  module Engines
    # Suggests a "exact" fielded search the eliminates slop, stemming and anchoring(?)
    class ExactSearch < Engine
      Registry.register(self)

      BASE_ACTIONS_WEIGHT = 9

      EXACT_SUGGESTIVE_PATTERN = /["*!+-]|\b(?:AND|OR)\b/

      # @param query [String]
      # @return [Boolean]
      def self.suggest?(query)
        query.match?(EXACT_SUGGESTIVE_PATTERN)
      end

      # @return [Suggester::Suggestions::Suggestion]
      def actions
        Suggestions::Suggestion.new(entries: [Action.new(label: label, url: url)],
                                    engine_weight: self.class.actions_weight)
      end

      private

      # @return [String]
      def label
        I18n.t('suggestions.engines.exact_search.label', query: query)
      end

      # @return [String]
      def url
        URI::HTTPS.build(host: Settings.suggester.digital_catalog.host,
                         query: { search_field: 'exact_search', q: query }.to_query).to_s
      end
    end
  end
end
