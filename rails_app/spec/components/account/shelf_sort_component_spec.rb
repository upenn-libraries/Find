# frozen_string_literal: true

describe Account::ShelfSortComponent, type: :components do
  let(:listing) { create(:shelf_listing, sort: :title, order: :asc) }
  let(:rendered) do
    with_request_url('/account/requests?filters[]=holds') { render_inline(described_class.new(listing)) }
  end

  it 'shows the current sort on the button' do
    expect(rendered).to have_button I18n.t('blacklight.search.sort.label', field: 'title A to Z')
  end

  it 'marks the current sort in the menu' do
    expect(rendered.css('a[aria-current="page"]').text).to eq I18n.t('account.shelf.refine.sort.options.title.asc')
  end

  it 'links to each sort, keeping the filter' do
    expect(rendered).to have_link I18n.t('account.shelf.refine.sort.options.due_date.desc'),
                                  href: requests_path(filters: ['holds'], sort: 'due_date_desc')
  end
end
