# frozen_string_literal: true

describe Account::ShelfListingComponent, type: :components do
  let(:rendered) { render_inline(described_class.new(listing)) }

  context 'with entries' do
    let(:listing) { create(:shelf_listing) }

    it 'links to each entry' do
      listing.each do |entry|
        expect(rendered).to have_link entry.title, href: request_path(entry.system, entry.type, entry.id)
      end
    end
  end

  context 'with an empty shelf' do
    let(:listing) { create(:shelf_listing, entries: []) }

    it 'says so, with a way forward' do
      expect(rendered).to have_text('Nothing on your shelf yet').and have_link('Start searching')
    end
  end

  context 'with nothing of the kinds chosen' do
    let(:listing) { create(:shelf_listing, entries: [create(:ils_loan)], filters: %i[holds scans]) }

    it 'names the kinds' do
      expect(rendered).to have_text I18n.t('account.shelf.none_of_kind', kind: 'holds or scans')
    end
  end
end
