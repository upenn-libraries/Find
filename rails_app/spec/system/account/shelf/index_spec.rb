# frozen_string_literal: true

require 'system_helper'

describe 'Account Shelf index page' do
  let(:user) { create(:user) }
  let(:shelf_service) { instance_double(Shelf::Service) }
  let(:shelf_listing) { create(:shelf_listing) }

  before do
    login_as user
    # Stub Shelf Listing
    allow(Shelf::Service).to receive(:new).with(user.uid).and_return(shelf_service)
    allow(shelf_service).to receive(:find_all).with(no_args).and_return(shelf_listing)

    page.driver.browser.disable_javascript
    visit requests_path
  end

  it 'displays all entries' do
    shelf_listing.map(&:title).each do |title|
      expect(page).to have_text(title)
    end
  end

  context 'when displaying loans' do
    let(:loan) { shelf_listing.find(&:ils_loan?) }

    it 'shows all expected information' do
      expect(page).to have_text(loan.title)
      expect(page).to have_text(loan.status)
    end

    it 'show renew all button' do
      expect(page).to have_button I18n.t('account.shelf.renew_all.button')
    end
  end

  context 'when there are no loans' do
    let(:shelf_listing) { create(:shelf_listing, entries: [create(:ils_hold), create(:ill_transaction)]) }

    it 'shows the renew all button as unavailable, with the reason' do
      button = find_button(I18n.t('account.shelf.renew_all.button'), exact: false)
      expect(button['aria-disabled']).to eq 'true'
      expect(button['aria-label']).to include I18n.t('account.shelf.renew_all.unavailable')
    end
  end

  context 'when display ill transaction' do
    let(:transaction) { shelf_listing.find(&:ill_transaction?) }

    it 'shows all expected information' do
      expect(page).to have_text transaction.title
      expect(page).to have_text I18n.t('account.shelf.steps.received')
    end
  end

  context 'when displaying hold' do
    let(:hold) { shelf_listing.find(&:ils_hold?) }

    it 'shows all expected information' do
      expect(page).to have_text hold.title
      expect(page).to have_text I18n.t('account.shelf.steps.in_progress')
    end
  end

  context 'when sorting results' do
    let(:sorted_shelf_listing) { create(:shelf_listing, sort: :title, order: :asc) }

    before do
      allow(shelf_service).to receive(:find_all).with(sort: :title, order: :asc).and_return(sorted_shelf_listing)

      # The sort leads the filters column, as it does on search results. JavaScript is off here, so Apply submits.
      within('.fi-shelf__filters') do
        find_by_id('shelf-sort-select').select I18n.t('account.shelf.refine.sort.options.title.asc')
        click_on I18n.t('blacklight.search.sort.apply')
      end
    end

    it 'applies the sort' do
      expect(page).to have_select 'shelf-sort-select', selected: I18n.t('account.shelf.refine.sort.options.title.asc')
    end
  end

  context 'when filtering results' do
    let(:filtered_shelf_listing) { create(:shelf_listing, entries: [create(:ils_hold), create(:ill_transaction)]) }
    let(:loan) { shelf_listing.find(&:ils_loan?) }

    before do
      # Stub Shelf Filtered Listing
      allow(shelf_service).to receive(:find_all).with(filters: %i[holds]).and_return(filtered_shelf_listing)

      # The filters are links, like a catalog facet
      within('.fi-shelf__filters') { click_link I18n.t('account.shelf.filters.holds') }
    end

    it 'applies the filter' do
      filtered_shelf_listing.map(&:title).each do |title|
        expect(page).to have_text(title)
      end
      expect(page).not_to have_text(loan.title)
    end
  end
end
