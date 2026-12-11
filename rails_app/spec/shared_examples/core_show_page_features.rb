# frozen_string_literal: true

# Shared example to be able to test features across different types of records.
shared_examples 'core show page features' do
  let(:params) { {} }

  before { visit solr_document_path(mms_id, params: params) }

  it 'shows document' do
    expect(page).to have_selector 'div.document-main-section'
  end

  it 'shows some item metadata' do
    expect(page).to have_selector 'dd.blacklight-format_facet'
  end

  it 'displays all entries with one open' do
    expect(page).to have_selector('details.fi-inventory__option', count: entries.count)
    expect(page).to have_selector('details.fi-inventory__option[open]', count: 1)
  end

  it 'does not show the incomplete holdings message' do
    expect(page).not_to have_text I18n.t('inventory.incomplete_inventory')
  end

  it 'opens the first entry by default' do
    expect(page).to have_selector("details#option_#{entries.first.id}[open]")
  end

  it 'displays correct information in the open entry' do
    within('details.fi-inventory__option[open]') do
      expect(page).to have_content entries.first.description
      expect(page).to have_content entries.first.coverage_statement
    end
  end

  it 'updates the url with holding ID' do
    expect(page).to have_current_path(solr_document_path(mms_id, params: { hld_id: entries.first.id }))
  end

  context 'when holding_id is provided in params' do
    let(:params) { { hld_id: entries.second.id } }

    it 'displays all entries with one open' do
      expect(page).to have_selector('details.fi-inventory__option', count: entries.count)
      expect(page).to have_selector('details.fi-inventory__option[open]', count: 1)
    end

    it 'opens the second entry' do
      expect(page).to have_selector("details#option_#{entries.second.id}[open]")
    end

    it 'displays data for the second entry' do
      within('details.fi-inventory__option[open]') do
        expect(page).to have_content entries.second.description
        expect(page).to have_content entries.second.coverage_statement
      end
    end
  end

  context 'when clicking on an entry' do
    before do
      find("details#option_#{entries.second.id} > summary").click
    end

    it 'opens the entry' do
      expect(page).to have_selector("details#option_#{entries.second.id}[open]")
    end

    it 'displays data for the entry' do
      within("details#option_#{entries.second.id}") do
        expect(page).to have_content entries.second.description
        expect(page).to have_content entries.second.coverage_statement
      end
    end

    it 'updates the url with holding ID' do
      expect(page).to have_current_path(solr_document_path(mms_id, params: { hld_id: entries.second.id }))
    end
  end
end
