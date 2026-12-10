# frozen_string_literal: true

module Suggester
  module Engines
    # Suggests a fielded title search
    class TitleSearch < Engine
      Registry.register(self)

      BASE_ACTIONS_WEIGHT = 5

      # @return [Suggester::Suggestions::Suggestion]
      def actions
        Suggestions::Suggestion.new(entries: [Action.new(label: label, url: url)],
                                    engine_weight: self.class.actions_weight)
      end

      private

      # @return [String]
      def label
        I18n.t('suggestions.engines.title_search.label', query: query)
      end

      # @return [String]
      def url
        uri = URI(Settings.suggester.digital_catalog.base_url)
        uri.query = { search_field: 'title_search', q: query }.to_query
        uri.to_s
      end
    end
  end
end
