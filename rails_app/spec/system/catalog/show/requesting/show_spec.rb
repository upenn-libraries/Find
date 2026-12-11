# frozen_string_literal: true

require 'system_helper'

describe 'Catalog show page requesting behaviors' do
  include_context 'with print monograph record with 2 physical entries'
  include_context 'with empty hathi response'

  let(:user) { create(:user) }
  let(:mms_id) { print_monograph_bib }

  context 'when logged in' do
    include_context 'with mocked illiad_record on user'

    let(:entries) { print_monograph_entries }
    # The second copy's option: the options are an accordion, each a details whose summary names its copy
    let(:second_option) { find('summary', text: entries.second.description).find(:xpath, '..') }

    before do
      # The record page asks the shelf whether this record is already on it; here it isn't
      allow(Shelf::Service).to receive(:new).with(user.uid).and_return(instance_double(Shelf::Service, find_all: []))
      login_as user
      visit solr_document_path(mms_id)
      find('summary', text: entries.second.description).click
    end

    context 'when adding comments to a request' do
      let(:item) { build :item }

      before do
        page.document.synchronize do
          allow(Inventory::Item).to receive(:find_all).and_return([item])
          second_option.find('details.fi-fulfillment > summary').click
          second_option.find("input#delivery_pickup_#{item.holding_id}").trigger('click')
        end
      end

      it 'shows a way to add comments when the option is changed from scan' do
        within('#add-comments') do
          expect(page).to have_selector 'summary', text: I18n.t('requests.form.add_comments')
        end
      end

      it 'hides the comments area when the option is changed back to scan' do
        find("input#delivery_electronic_#{item.holding_id}").trigger('click')
        within('form.fi-fulfillment-form') do
          expect(page).not_to have_selector '#add-comments'
        end
      end

      it 'expands the comments area when the summary is clicked' do
        find('#add-comments > summary').click
        within('#add-comments') do
          expect(page).to have_selector 'textarea#comments'
        end
      end
    end
  end

  context 'when not logged in' do
    # One copy, so its option is open on arrival
    before { visit solr_document_path(mms_id) }

    context 'with an item at the archives' do
      let(:print_monograph_entries) do
        [create(:physical_entry, mms_id: print_monograph_bib, holding_id: '1234',
                                 library_code: Settings.fulfillment.restricted_libraries.archives)]
      end

      it 'shows the links to the archives in place of a request button' do
        expect(page).to have_link 'Plan a visit', href: I18n.t('urls.requesting_info.archives_visit')
        expect(page).to have_no_text I18n.t('requests.form.log_in_to_request_item')
      end
    end

    context 'with an item at HSP' do
      let(:print_monograph_entries) do
        [create(:physical_entry, mms_id: print_monograph_bib, holding_id: '1234',
                                 library_code: Settings.fulfillment.restricted_libraries.hsp)]
      end

      it 'shows the link to request an appointment' do
        expect(page).to have_link I18n.t('requests.form.buttons.hsp'),
                                  href: I18n.t('urls.requesting_info.hsp_appointment')
      end
    end
  end
end
