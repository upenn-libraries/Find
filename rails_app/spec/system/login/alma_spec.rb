# frozen_string_literal: true

require 'system_helper'

describe 'index page' do
  let(:user) { build(:user, :alma_authenticated) }
  let(:alma_user_group) { { 'value' => 'patron' } }

  include_context 'with User.new returning user'
  include_context 'with mock alma_record on user having alma_user_group user group'

  before do
    page.driver.browser.disable_javascript
    visit alma_login_path
  end

  context 'when Alma authentication succeeds' do
    before do
      allow(User).to receive(:authenticated_by_alma?).and_return(true)
    end

    # No banner on success: the header's account state is the confirmation
    it 'logs in and lands on the home page without a banner' do
      fill_in :email, with: user.email
      fill_in :password, with: '123456789'
      within('.fi-login__courtesy-borrower') { click_on I18n.t('login.alma.login') }
      expect(page).to have_current_path(root_path)
      expect(page).to have_no_selector('div.alert')
    end
  end

  context 'when Alma authentication fails' do
    before do
      allow(User).to receive(:authenticated_by_alma?).and_return(false)
    end

    it 'renders failure message' do
      fill_in :email, with: user.email
      fill_in :password, with: '123456789'
      within('.fi-login__courtesy-borrower') { click_on I18n.t('login.alma.login') }
      expect(page).to have_selector('div.alert', text: I18n.t('devise.omniauth_callbacks.alma_failure'))
    end
  end
end
