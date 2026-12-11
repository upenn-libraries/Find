# frozen_string_literal: true

describe Inventory::Full::Entry::ElectronicComponent, type: :components do
  subject(:rendered) { render_inline(described_class.new(entry: entry)) }

  context 'with an available resource' do
    let(:entry) { create(:electronic_entry) }

    it 'renders the status and its description' do
      expect(rendered).to have_text I18n.t('alma.availability.electronic.available.label')
      expect(rendered).to have_text I18n.t('alma.availability.electronic.available.description')
    end
  end

  context 'with a resource whose access varies' do
    let(:entry) { create(:electronic_entry, activation_status: Inventory::Constants::CHECK_HOLDINGS) }

    it 'links the description to the Request an item form' do
      expect(rendered).to have_text I18n.t('alma.availability.electronic.check_holdings.label')
      expect(rendered).to have_link 'request a copy', href: ill_new_request_path
    end
  end

  context 'with a resource we cannot open' do
    let(:entry) { create(:electronic_entry, activation_status: Inventory::Constants::ELEC_UNAVAILABLE) }

    it 'links the description to the Request an item form' do
      expect(rendered).to have_text I18n.t('alma.availability.electronic.unavailable.label')
      expect(rendered).to have_link 'Request it', href: ill_new_request_path
    end
  end
end
