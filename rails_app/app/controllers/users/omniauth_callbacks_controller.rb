# frozen_string_literal: true

module Users
  # custom Omniauth callbacks
  class OmniauthCallbacksController < Devise::OmniauthCallbacksController
    skip_before_action :verify_authenticity_token, only: %i[developer failure saml]

    def developer
      user = User.from_omniauth_developer(request.env['omniauth.auth'])
      if user.alma_record?
        handle_user(user: user, kind: 'developer')
      else
        user.destroy if user.new_record?
        redirect_to login_path
        set_flash_message(:alert, :alma_failure)
      end
    end

    def saml
      user = User.from_omniauth_saml(request.env['omniauth.auth'])
      if user.alma_record?
        handle_user(user: user, kind: I18n.t('devise.omniauth_callbacks.saml_display_value'))
      else
        user.destroy if user.new_record?
        redirect_to login_path
        set_flash_message(:alert, :alma_failure)
      end
    end

    # Alma logins usernames are explicitly case-insensitive. Alma auth API performs a case-insensitive check.
    def alma
      if User.authenticated_by_alma?(request.env['omniauth.auth'].credentials)
        user = User.from_omniauth_alma(request.env['omniauth.auth'])
        handle_user(user: user, kind: I18n.t('devise.omniauth_callbacks.alma_display_value'))
      else
        redirect_to alma_login_path
        set_flash_message(:alert, :alma_failure)
      end
    end

    def failure
      flash.alert = 'Problem with authentication, try again.'
      redirect_to root_path
    end

    private

    # Sign in, and store the user's name (from the already loaded Alma record) in the session so it can be displayed
    # without an Alma API call.
    # @param [User] user
    def sign_in_and_remember_name(user)
      sign_in_and_redirect user, event: :authentication
      session[:full_name] = user.full_name
    end

    # @param [User] user
    # @param [String] kind
    def handle_user(user:, kind:)
      # Caching Alma group code in DB at login time. Subsequent user requests will use this value.
      # This means that a user will have to logout and log back in to refresh their ILS group.
      user.ils_group = user.alma_record.user_group['value']

      if user.save
        sign_in_and_remember_name(user)
        set_flash_message(:notice, :success, kind: kind) if is_navigational_format?
      else
        set_flash_message(:notice, :failure, kind: kind, reason: user.errors.to_a.join(', ')) if is_navigational_format?
        redirect_to login_path
      end
    end
  end
end
