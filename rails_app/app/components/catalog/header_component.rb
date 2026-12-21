# frozen_string_literal: true

# Based off of class from Blacklight v9.2.1
module Catalog
  # Our HeaderComponent that displays the Web Component header and the search bar component
  class HeaderComponent < Blacklight::Component
    renders_one :search_bar, lambda { |component: Catalog::SearchNavbarComponent|
      component.new(blacklight_config: blacklight_config)
    }

    attr_reader :blacklight_config, :user, :name, :theme

    # @param blacklight_config [Blacklight::Configuration]
    # @param user [User]
    # @param name [String, nil] the person's name, remembered in the session at login
    # @param theme [Symbol] :light, or :dark when the header sits on a hero's picture
    def initialize(blacklight_config:, user:, name: nil, theme: :light)
      @blacklight_config = blacklight_config
      @user = user
      @name = name
      @theme = theme
    end

    # Hack from Blacklight::HeaderComponent so that the default lambdas are triggered
    # so that we don't have to do c.with_search_bar() in the call.
    def before_render
      with_search_bar unless search_bar || on_hero?
    end

    # On a hero the search box sits under the hero's heading, so the header leaves it out
    # @return [Boolean]
    def on_hero?
      theme.to_s == 'dark'
    end

    # @return [String] the menu's log out description, naming the user when we know their name
    def log_out_description
      name.present? ? t('menu.log_out_description_named', name: name) : t('menu.log_out_description')
    end

    # Memoize alerts to prevent doubling database queries
    # @return [ActiveRecord::Relation<Alert>]
    def alerts
      @alerts ||= Alert.all
    end

    # Join alert text values for display
    # @return [String]
    def joined_alert_values
      alerts.filter_map { |alert| alert.text if alert.on }.join
    end

    # Check if the alert has been dismissed. Since there are two alerts that are joined into one, we just look for
    # the most recently updated alert and compare it to the session variable.
    # @return [TrueClass, FalseClass]
    def alerts_dismissed?
      return false if session[:alert_dismissed_at].blank?

      alerts.max_by(&:updated_at).updated_at < session[:alert_dismissed_at]
    end
  end
end
