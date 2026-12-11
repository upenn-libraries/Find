# frozen_string_literal: true

module Catalog
  # Extends Blacklight v9.2.1 component to render the record's tools as a row of buttons or as a menu. The bookmark
  # is left out of the row because the record shows it beside the title.
  class ShowToolsComponent < Blacklight::Document::ShowToolsComponent
    # @param variant [Symbol] :row for a row of buttons, or :menu for a dropdown menu with the bookmark first
    def initialize(variant: :row, **)
      super(**)
      @variant = variant
    end

    # @return [Boolean]
    def menu?
      @variant == :menu
    end

    # @return [Boolean]
    def render?
      super && tools.any?
    end

    # @return [Array<Blacklight::Configuration::ToolConfig>]
    def tools
      actions.reject { |action| action.name == :bookmark }
    end

    # The bookmark as a menu item
    # @return [ActiveSupport::SafeBuffer, nil]
    def bookmark
      action = actions.find { |tool| tool.name == :bookmark }
      render(action.component.new(document: document, action: action, variant: :menu_item)) if action
    end

    # @param action [Blacklight::Configuration::ToolConfig]
    # @return [Blacklight::Document::ActionComponent]
    def tool(action, **)
      Blacklight::Document::ActionComponent.new(document: document, action: action,
                                                url_opts: Blacklight::Parameters.sanitize(params.to_unsafe_h), **)
    end
  end
end
