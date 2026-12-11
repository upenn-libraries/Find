# frozen_string_literal: true

module Account
  # Renders the navigation cards on the account show page.
  class ShowComponent < ViewComponent::Base
    attr_reader :user, :name

    delegate :courtesy_borrower?, to: :user

    # @param user [User, nil]
    # @param name [String, nil] the person's name, remembered in the session at login
    def initialize(user:, name: nil)
      @user = user
      @name = name
    end

    # The log out card's line: who is logged in, when Alma gives us a name
    # @return [String]
    def log_out_description
      name.present? ? t('menu.log_out_description_named', name: name) : t('menu.log_out_description')
    end
  end
end
