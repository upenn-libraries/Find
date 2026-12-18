# frozen_string_literal: true

describe Account::ShelfListingFiltersComponent, type: :components do
  let(:listing) { create(:shelf_listing, filters: %i[holds]) }
  let(:rendered) do
    with_request_url('/account/requests?sort=title_asc') { render_inline(described_class.new(listing)) }
  end

  it 'names the filter' do
    expect(rendered).to have_css 'summary', text: I18n.t('account.shelf.filters.kind')
  end

  # The listing has a loan, a hold and an interlibrary loan request, which counts as a hold
  it 'shows how many entries of each kind there are, before filtering' do
    expect(rendered.css('.facet-count').map(&:text)).to eq %w[1 2 0]
  end

  it 'links to add a kind, keeping the others and the sort' do
    expect(rendered).to have_link I18n.t('account.shelf.filters.loans'),
                                  href: requests_path(filters: %w[holds loans], sort: 'title_asc')
  end

  it 'links to remove a chosen kind' do
    expect(rendered).to have_link I18n.t('blacklight.search.facets.selected.remove'),
                                  href: requests_path(sort: 'title_asc')
  end
end
