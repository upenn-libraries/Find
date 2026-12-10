# frozen_string_literal: true

module Suggester
  module Engines
    # Suggests a search for the query within 'Online Access'
    class OnlineAccess < Engine
      Registry.register(self)

      BASE_ACTIONS_WEIGHT = 2

      # @return [Suggester::Suggestions::Suggestion]
      def actions
        Suggestions::Suggestion.new(
          entries: [
            Action.new(label: label, url: url)
          ], engine_weight: self.class.actions_weight
        )
      end

      # @return [String]
      def url
        uri = URI(Settings.suggester.digital_catalog.base_url)
        uri.query = { "f[access_facet][]": 'Online', q: query }.to_query
        uri.to_s
      end

      private

      # @return [String]
      def label
        I18n.t('suggestions.engines.online_access_search.label', query: query)
      end
    end
  end
end
