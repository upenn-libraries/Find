# frozen_string_literal: true

describe AdditionalResults::Sources::SummonComponent, type: :components do
  include Articles::ApiMocks::Search

  let(:component) { described_class.new(query: 'book') }
  let(:rendered) { render_inline(component) }

  before { stub_summon_search_success(query: 'book', fixture: 'book.json') }

  it 'links each result to Articles+' do
    expect(rendered).to have_link(component.documents.first.title, exact: false)
  end

  it 'links to all the results' do
    expect(rendered).to have_link(I18n.t('search_aside.articles.all_results'), href: component.summon_url)
  end

  it 'describes Articles+ and links to its guide' do
    expect(rendered).to have_link(I18n.t('search_aside.articles.about_guide'),
                                  href: I18n.t('urls.guides.articles'), visible: :all)
  end

  describe 'the number of results, for the heading of the search aside' do
    let(:total) { rendered.at_css('[data-search-aside-total]')['data-search-aside-total'] }

    before { allow(component.search).to receive(:record_count).and_return(count) }

    context 'with fewer than a thousand results' do
      let(:count) { 847 }

      it('is the number') { expect(total).to eq '847' }
    end

    context 'with thousands of results' do
      let(:count) { 1234 }

      it('is abbreviated to K') { expect(total).to eq '1.2K' }
    end

    context 'with millions of results' do
      let(:count) { 27_509_957 }

      it('is abbreviated to M') { expect(total).to eq '28M' }
    end
  end
end
