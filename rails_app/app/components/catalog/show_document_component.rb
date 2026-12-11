# frozen_string_literal: true

module Catalog
  # DocumentComponent that inherits from Blacklight::DocumentComponent (from Blacklight v9.2.1) in order to display
  # inventory information and provide other customizations.
  class ShowDocumentComponent < Blacklight::DocumentComponent
    renders_one :inventory_options, lambda {
      Inventory::Full::OptionsComponent.new(inventory: @inventory, selected_id: @selected_id, user: @user,
                                            notice: shelf_notice)
    }

    # @option params [ActionController::Parameters] parameters from request
    # @option user [User] current user
    # @option search_context [Hash, nil] the previous and next documents in the search this came from
    # @option search_session [Search, nil] the search this came from
    def initialize(**args)
      super(**args.except(:user, :params, :search_context, :search_session))
      @inventory = @document.full_inventory
      @selected_id = args[:params][:hld_id]
      @user = args[:user]
      @search = args.slice(:search_context, :search_session)
    end

    # A lazy-loaded frame that tells a logged in user when this record is already on their shelf
    # @return [ActiveSupport::SafeBuffer, nil]
    def shelf_notice
      return unless @user

      id = document.id
      helpers.turbo_frame_tag("shelf_record_#{id}", src: helpers.record_requests_path(mms_id: id), loading: 'lazy')
    end

    # Back to results, previous and next, when the record was reached from a search
    # @return [ActiveSupport::SafeBuffer, String]
    def search_context
      render(view_config.document_header_component.new(document: document, **@search))
    end

    # The title with the bookmark beside it or, on narrow screens, the tools menu
    # @return [ActiveSupport::SafeBuffer]
    def page_intro
      tag.div(safe_join([title, tag.div(bookmark, class: 'fi-record__bookmark'), tools_menu]),
              class: 'fi-record__header pl-flex pl-gap-s')
    end

    # @return [ActiveSupport::SafeBuffer, nil]
    def bookmark
      action = helpers.document_actions(document).find { |tool| tool.name == :bookmark }
      render(action.component.new(document: document, action: action)) if action
    end

    # @return [ActiveSupport::SafeBuffer, String]
    def tools
      render(view_config.show_tools_component.new(document: document))
    end

    # The tools and the bookmark as a menu, for narrow screens
    # @return [ActiveSupport::SafeBuffer, String]
    def tools_menu
      render(view_config.show_tools_component.new(document: document, variant: :menu))
    end

    # @return [Array] classes to use for component element
    def classes
      super.append('fi-record__main')
    end

    def before_render
      super
      with_inventory_options unless inventory_options
    end
  end
end
