# frozen_string_literal: true

describe Account::ShelfSortComponent, type: :components do
  let(:listing) { create(:shelf_listing, sort: :title, order: :asc) }
  let(:rendered) do
    with_request_url('/account/requests?filters[]=holds') { render_inline(described_class.new(listing)) }
  end

  it 'heads the select "Sort by"' do
    expect(rendered).to have_css 'h2', text: I18n.t('blacklight.search.sort.heading')
  end

  it 'selects the current sort' do
    expect(rendered).to have_select 'sort', selected: I18n.t('account.shelf.refine.sort.options.title.asc')
  end

  it 'offers each sort' do
    expect(rendered).to have_select 'sort', with_options: [I18n.t('account.shelf.refine.sort.options.due_date.desc')]
  end

  it 'keeps the filter when the sort changes' do
    expect(rendered).to have_field 'filters[]', type: 'hidden', with: 'holds'
  end

  it 'submits to the shelf' do
    expect(rendered).to have_css "form[action='#{requests_path}'][method='get']"
  end
end
