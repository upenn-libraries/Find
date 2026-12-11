# frozen_string_literal: true

describe Inventory::Full::Entry::ResourceLinkComponent, type: :components do
  subject(:rendered) { render_inline(described_class.new(entry: entry)) }

  context 'with a Colenda 856 entry' do
    let(:entry) { create(:colenda_resource_link_entry) }

    it 'renders the full description' do
      expect(rendered).to have_text entry.description
    end

    # The View online button is the entry's action (Inventory::Full::Entry::ActionComponent), not part of its details
    it 'renders the availability without the call to action' do
      expect(rendered).to have_text entry.human_readable_status
      expect(rendered).to have_no_link I18n.t('inventory.online_cta')
    end
  end

  context 'with an entry with a website_name' do
    let(:entry) { create(:digital_collections_resource_link_entry) }

    it 'renders the description' do
      expect(rendered).to have_text entry.description
    end

    it 'renders the coverage information' do
      expect(rendered).to have_text entry.coverage_statement
    end
  end
end
