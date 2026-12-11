# frozen_string_literal: true

describe Account::ShelfConstraintsComponent, type: :components do
  let(:rendered) do
    with_request_url('/account/requests?sort=title_asc') { render_inline(described_class.new(listing)) }
  end

  context 'with no filter applied' do
    let(:listing) { create(:shelf_listing) }

    it 'renders nothing' do
      expect(rendered.to_html).to be_blank
    end
  end

  context 'with filters applied' do
    let(:listing) { create(:shelf_listing, filters: %i[holds scans]) }

    it 'shows each filter' do
      expect(rendered).to have_text(I18n.t('account.shelf.filters.holds'))
        .and have_text(I18n.t('account.shelf.filters.scans'))
    end

    it 'links to remove a filter, keeping the others and the sort' do
      label = I18n.t('blacklight.search.filters.remove.label_value',
                     label: I18n.t('account.shelf.filters.kind'), value: I18n.t('account.shelf.filters.holds'))
      expect(rendered).to have_link label, href: requests_path(filters: ['scans'], sort: 'title_asc')
    end
  end
end
