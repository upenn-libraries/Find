# frozen_string_literal: true

describe Catalog::SortDropdownComponent, type: :components do
  let(:choices) { [%w[Relevance relevance], ['Title, A to Z', 'title_asc']] }
  let(:search_state) { Blacklight::SearchState.new({}, CatalogController.blacklight_config) }
  let(:rendered) do
    with_request_url('/catalog') do
      render_inline(described_class.new(param: 'sort', choices: choices, search_state: search_state,
                                        selected: 'relevance'))
    end
  end

  it 'puts the selected option in sentence case on the button' do
    expect(rendered).to have_button(I18n.t('blacklight.search.sort.label_html', field: 'relevance'))
  end

  it 'keeps the options as they are labelled' do
    expect(rendered).to have_link('Relevance')
  end
end
