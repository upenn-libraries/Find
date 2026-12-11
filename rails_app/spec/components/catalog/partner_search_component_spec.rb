# frozen_string_literal: true

describe Catalog::PartnerSearchComponent, type: :components do
  let(:search_state) { Blacklight::SearchState.new(params, CatalogController.blacklight_config) }
  let(:rendered) { render_inline(described_class.new(search_state: search_state)) }
  let(:button) { I18n.t('search.partner_search.button') }

  context 'with a keyword search' do
    let(:params) { { q: 'cats and dogs' } }

    it 'sends the query on to the partner catalog' do
      expect(rendered).to have_link(button, href: /lookfor=cats\+and\+dogs/)
    end
  end

  context 'with an advanced search' do
    let(:params) { { clause: { '0' => { field: 'title', query: 'cats' }, '1' => { field: 'author', query: '' } } } }

    it 'sends the queries from its fields on' do
      expect(rendered).to have_link(button, href: /lookfor=cats&/)
    end
  end

  context 'without a query' do
    let(:params) { { f: { format_facet: ['Book'] } } }

    it 'links to the partner catalog' do
      expect(rendered).to have_link(button, href: I18n.t('urls.external_services.borrowdirect'))
    end
  end
end
