# frozen_string_literal: true

module Suggester
  module Engines
    # Suggests an "exact" fielded search that doesn't include word stemming
    class ExactSearch < Engine
      Registry.register(self)

      BASE_ACTIONS_WEIGHT = 9

      EXACT_SUGGESTIVE_PATTERN = /
  \A                                          # from the start of the query
  (?=.*                                       # require, somewhere ahead, content that is:
    (?<![[:alnum:]])                          #   at the start of a word
    (?!(?:AND|OR|NOT)(?![[:alnum:]]))         #   and is not a standalone operator,
    [[:alnum:]]                               #   and begins with a letter or digit
  )                                           #
  .*?(?:["*!+-]|\b(?:AND|OR|NOT)\b)           # then find any special character or whole-word operator
/x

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
        uri = URI(Settings.suggester.digital_catalog.base_url)
        uri.query = { search_field: 'all_fields_exact', q: query }.to_query
        uri.to_s
      end
    end
  end
end
