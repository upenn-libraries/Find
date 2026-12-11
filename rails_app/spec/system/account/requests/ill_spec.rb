# frozen_string_literal: true

require 'system_helper'

describe 'Account Request ILL form' do
  include Alma::ApiMocks::User

  include_context 'with mocked illiad_record on user'

  let(:user) { create(:user, ils_group: ils_group) }
  let(:open_params) { {} }
  let(:ils_group) { 'undergrad' }

  before do
    stub_alma_user_find_success(id: user.uid, response_body: create(:alma_user_response))
    login_as user
    visit ill_new_request_path(**open_params)
  end

  it 'does not display option to proxy' do
    expect(page).not_to have_text I18n.t('account.ill.form.proxy.prompt')
  end

  context 'when the user is ineligible for ILL services' do
    let(:ils_group) { Settings.fulfillment.ill_restricted_user_groups.sample }

    it 'redirects the user and shows an explanatory message with link to ILL guide' do
      expect(page).not_to have_text I18n.t('account.ill.page_lede')
      expect(page).to have_link 'See who can use the service and what to do instead', href: I18n.t('urls.guides.ill')
    end
  end

  context 'when request has open params' do
    let(:open_params) { { 'requesttype' => 'book', 'booktitle' => 'Gone with the Wind', 'au' => 'Margaret Mitchell' } }

    it 'opens appropriate form' do
      expect(page).to have_button I18n.t('account.ill.request_type.loan'), class: 'active'
      expect(page).to have_button I18n.t('account.ill.request_type.scan'), class: '!active'
    end

    it 'populates title field' do
      expect(page).to have_field 'title', with: 'Gone with the Wind'
    end

    it 'populates author field' do
      expect(page).to have_field 'author', with: 'Margaret Mitchell'
    end
  end

  context 'when request does not have open params' do
    it 'does not open either form' do
      expect(page).to have_button I18n.t('account.ill.request_type.loan'), class: '!active'
      expect(page).to have_button I18n.t('account.ill.request_type.scan'), class: '!active'
    end
  end

  context 'when request has a requestype that is not book or article' do
    let(:open_params) { { 'requesttype' => 'invalid', 'title' => 'Gone with the Wind' } }

    it 'opens article form (the default)' do
      expect(page).to have_button I18n.t('account.ill.request_type.loan'), class: '!active'
      expect(page).to have_button I18n.t('account.ill.request_type.scan'), class: 'active'
    end

    it 'populates the title field' do
      expect(page).to have_field 'title', with: 'Gone with the Wind'
    end
  end

  context 'when form is submitting with missing required fields' do
    before do
      page.document.synchronize do
        click_button I18n.t('account.ill.request_type.loan')
        fill_in I18n.t('account.ill.form.loan.author.label'), with: 'John Doe'
        click_button I18n.t('account.ill.form.loan.submit')
      end
    end

    it 'display error messages' do
      expect(page).to have_content I18n.t('account.ill.form.loan.title.help_text')
      expect(page).to have_content I18n.t('account.ill.form.loan.publication_year.help_text')
    end

    it 'does not display error message for author' do
      expect(page).not_to have_content I18n.t('account.ill.form.loan.author.help_text')
    end
  end

  context 'when pages input has more than 30 characters' do
    it 'limits the input to 30 characters' do
      page.document.synchronize do
        click_button I18n.t('account.ill.request_type.scan')
        fill_in I18n.t('account.ill.form.scan.pages'), with: 'x' * 31
      end
      expect(page).to have_field I18n.t('account.ill.form.scan.pages'), with: 'x' * 30
    end
  end

  context 'when request is being made by library staff' do
    let(:user) { create(:user, :library_staff) }

    it 'displays option to proxy request' do
      expect(page).to have_text I18n.t('account.ill.form.proxy.prompt')
    end

    context 'with proxy fields' do
      include_context 'with mocked alma_record on proxy user'

      let(:proxy) { Fulfillment::User.new('jdoe') }

      before do
        page.document.synchronize do
          allow(Illiad::User).to receive(:find).with(id: proxy.uid).and_return(create(:illiad_user))
          fill_in I18n.t('account.ill.form.proxy.pennkey'), with: proxy.uid
          click_button I18n.t('account.ill.form.proxy.submit')
        end
      end

      it 'displays proxied request alert' do
        expected_text = ActionView::Base.full_sanitizer.sanitize(
          I18n.t('account.ill.proxy_alert_html', name: proxy.full_name, group: proxy.ils_group_name)
        )
        expect(page).to have_text expected_text
      end

      it 'fills in proxied user id' do
        expect(page).to have_field :proxy_for, with: proxy.uid, type: :text
      end

      it 'adds hidden fields with proxied user id' do
        expect(page).to have_field :proxy_for, with: proxy.uid, type: :hidden, count: 2
      end
    end
  end
end
