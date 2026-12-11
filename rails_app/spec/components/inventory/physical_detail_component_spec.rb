# frozen_string_literal: true

describe Inventory::PhysicalDetailComponent, type: :components do
  subject(:rendered) { render_inline(described_class.new(holding: holding, coverage: coverage)) }

  let(:holding) { build(:holding) }
  let(:coverage) { nil }

  it 'renders the holdings statements' do
    expect(rendered).to have_text I18n.t('inventory.detail.volumes')
    expect(rendered).to have_text '1965-1971'
  end

  it 'renders the notes' do
    expect(rendered).to have_text I18n.t('inventory.detail.notes')
    expect(rendered).to have_text 'First note Second note Third note 2-First note 2-Second note'
  end

  context 'with a holding without statements' do
    before { allow(holding).to receive(:statements).and_return([]) }

    it 'renders nothing in place of the statements' do
      expect(rendered).to have_no_text I18n.t('inventory.detail.holdings')
    end

    context 'with coverage' do
      let(:coverage) { 'v.1-10' }

      it 'renders the coverage' do
        expect(rendered).to have_text I18n.t('inventory.detail.holdings')
        expect(rendered).to have_text 'v.1-10'
      end
    end
  end
end
