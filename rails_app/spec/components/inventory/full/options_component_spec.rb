# frozen_string_literal: true

describe Inventory::Full::OptionsComponent, type: :components do
  let(:inventory) { Inventory::List::Response.new(entries: entries) }
  let(:entries) { create_list(:physical_entry, 2, :multiple_items) }
  let(:selected_id) { nil }
  let(:component) { described_class.new(inventory: inventory, selected_id: selected_id) }

  describe '#open?' do
    context 'with a selected_id' do
      let(:selected_id) { entries.last.id }

      it 'returns true for an entry with the same id' do
        expect(component.open?(entries.last)).to be true
      end

      it 'returns false for an entry with a different id' do
        expect(component.open?(entries.first)).to be false
      end
    end

    context 'without a selected_id' do
      it 'returns true for the first entry' do
        expect(component.open?(entries.first)).to be true
      end

      it 'returns false for other entries' do
        expect(component.open?(entries.last)).to be false
      end
    end
  end

  describe 'rendering' do
    subject(:rendered) do
      # The HathiTrust frame's path takes the record id from the request
      with_request_url(solr_document_path('1234567890')) { render_inline(component) }
    end

    it 'renders the number of entries as a heading' do
      expect(rendered).to have_selector 'h2', text: I18n.t('inventory.show.heading', count: 2)
    end

    it 'renders a heading with the location of each physical entry' do
      expect(rendered).to have_selector 'h3', text: entries.first.human_readable_location, count: 2
    end

    it 'renders the status of each entry' do
      expect(rendered).to have_text entries.first.human_readable_status, minimum: 2
    end

    it 'renders the button to expand all entries' do
      expect(rendered).to have_button I18n.t('inventory.show.expand_all')
    end

    it 'opens only the first entry' do
      expect(rendered).to have_selector 'details[open]', text: entries.first.human_readable_location, count: 1
    end

    it 'does not render the incomplete inventory message' do
      expect(rendered).to have_no_text I18n.t('inventory.incomplete_inventory')
    end

    context 'with a single electronic entry' do
      let(:entries) { [create(:electronic_entry)] }

      it 'renders the entry description as its heading' do
        expect(rendered).to have_selector 'h3', text: entries.first.description
      end

      it 'does not render the button to expand all entries' do
        expect(rendered).to have_no_button I18n.t('inventory.show.expand_all')
      end

      it 'renders the link to the online resource' do
        expect(rendered).to have_link I18n.t('inventory.online_cta'), href: entries.first.href
      end
    end

    context 'with an incomplete inventory' do
      let(:inventory) { Inventory::List::Response.new(entries: entries, complete: false) }

      it 'renders the incomplete inventory message' do
        expect(rendered).to have_text I18n.t('inventory.incomplete_inventory')
      end
    end

    context 'with a notice' do
      let(:component) { described_class.new(inventory: inventory, selected_id: nil, notice: 'On your shelf') }

      it 'renders the notice' do
        expect(rendered).to have_text 'On your shelf'
      end
    end
  end
end
