# frozen_string_literal: true

require 'system_helper'

describe 'Catalog show page with a Physical record' do
  include_context 'with empty hathi response'

  context 'when viewing a print monograph record' do
    include_context 'with print monograph record with 2 physical entries'

    let(:mms_id) { print_monograph_bib }
    let(:entries) { print_monograph_entries }

    include_examples 'core show page features'

    it 'does not display the search input' do
      expect(page).not_to have_selector '.fi-search-list__input'
    end

    context 'when additional holding details can be retrieved from Alma' do
      it 'displays additional details/notes' do
        within("details#option_#{entries.first.id}") do
          expect(page).to have_text 'First note Second note Third note 2-First note 2-Second note'
        end
      end
    end
  end

  context 'when viewing a print monograph record with an alternate title' do
    include_context 'with print monograph with an entry with an alternate title'

    let(:mms_id) { print_monograph_bib }
    let(:entries) { print_monograph_entries }

    before { visit solr_document_path(mms_id) }

    it 'displays the title' do
      expect(page).to have_css 'h1', text: 'Edo / Nomura Kanentarō cho.'
    end

    it 'displays the alternate title' do
      within('hgroup', text: 'Edo / Nomura Kanentarō cho.') do
        expect(page).to have_text '江戶 野村兼太郎著.'
      end
    end
  end

  context 'when a record has many entries' do
    include_context 'with print monograph record with 9 physical entries'

    let(:mms_id) { print_monograph_bib }

    before { visit solr_document_path(mms_id) }

    it 'shows the search input' do
      within('.fi-search-list') do
        expect(page).to have_selector '.fi-search-list__input'
      end
    end

    it 'filters the holdings' do
      call_number = print_monograph_entries.last.description
      fill_in I18n.t('inventory.show.filter_list'), with: call_number
      expect(page).to have_selector('details.fi-inventory__option', count: 1, text: call_number)
    end
  end

  context 'when a record has entries in a temporary location' do
    include_context 'with print monograph record with an entry in a temp location'

    let(:mms_id) { print_monograph_bib }
    let(:entries) { print_monograph_entries }

    before { visit solr_document_path(mms_id) }

    it 'shows two inventory entries' do
      expect(page).to have_selector('details.fi-inventory__option', count: entries.count)
      expect(page).to have_selector('details.fi-inventory__option[open]', count: 1)
    end

    it 'shows the first entry on page load' do
      within('details.fi-inventory__option[open]') do
        expect(page).to have_content entries.first.description
        expect(page).to have_content entries.first.coverage_statement
      end
    end

    it 'opens the second entry if clicked' do
      all('details.fi-inventory__option > summary').last.click
      within(all('details.fi-inventory__option[open]').last) do
        expect(page).to have_content entries.second.description
        expect(page).to have_content entries.second.coverage_statement
      end
    end
  end
end
