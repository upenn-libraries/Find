# frozen_string_literal: true

require 'system_helper'

describe 'Catalog Index Page' do
  include Articles::ApiMocks::Search

  include_context 'with print monograph record with 2 physical entries'
  include_context 'with electronic journal record with 4 electronic entries'

  context 'without a search' do
    before { visit search_catalog_path }

    it 'offers browsing by access' do
      expect(page).to have_link I18n.t('home.browse.access.at_the_library.heading')
      expect(page).to have_link I18n.t('home.browse.access.online.heading')
    end

    it 'offers browsing by format' do
      expect(page).to have_link I18n.t('facets.format')
    end

    it 'does not display the facet sidebar' do
      expect(page).to have_no_css('div.blacklight-access_facet')
    end
  end

  context 'with an empty search' do
    include_context 'with empty hathi response'

    before { visit search_catalog_path(params: { q: '', search_field: 'all_fields' }) }

    it 'displays facets' do
      within('div.blacklight-access_facet') do
        expect(page).to have_text I18n.t('facets.access')
        expect(page).to have_text PennMARC::Access::AT_THE_LIBRARY
      end
    end

    it 'searches and returns all results' do
      expect(page).to have_selector 'article.document', count: 2
    end

    it 'does not show the search aside without a search term' do
      expect(page).to have_no_css 'aside.fi-search-aside'
    end

    it 'sorts the results from the sidebar' do
      within('#sidebar') do
        click_on I18n.t('blacklight.search.sort.label', field: I18n.t('sort.relevance').downcase)
        click_on I18n.t('sort.title_asc')
        expect(page).to have_button I18n.t('blacklight.search.sort.label', field: 'title, A to Z')
      end
    end

    it 'links to the record page' do
      within('article.document-position-1 .documentHeader h3') do
        expect(page).to have_link(href: solr_document_path(electronic_journal_bib))
      end
    end

    it 'displays 3 inventory entries for electronic record' do
      within("article.document[data-document-id=\"#{electronic_journal_bib}\"] .fi-options") do
        expect(page).to have_selector 'li.fi-option', count: 3
      end
    end

    it 'displays correct titles for all electronic entries' do
      within("article.document[data-document-id=\"#{electronic_journal_bib}\"] .fi-options") do
        electronic_journal_entries.first(3).each do |e|
          expect(page).to have_text(e.description)
        end
      end
    end

    it 'displays 2 inventory entries for physical record' do
      within("article.document[data-document-id=\"#{print_monograph_bib}\"] .fi-options") do
        expect(page).to have_selector 'li.fi-option', count: 2
      end
    end

    it 'displays correct titles for all physical entries' do
      within("article.document[data-document-id=\"#{print_monograph_bib}\"] .fi-options") do
        print_monograph_entries.each do |e|
          expect(page).to have_text(e.description)
        end
      end
    end

    it 'renders physical entries as inline summary fragments' do
      selectors = [
        'a.fi-option__link',
        'span.fi-option__field--status',
        'span.fi-option__field--location',
        'span.fi-option__field--call-number'
      ]
      within("article.document[data-document-id=\"#{print_monograph_bib}\"] .fi-options") do
        selectors.each { |selector| expect(page).to have_selector(selector) }
      end
    end

    it 'renders electronic entries as inline summary fragments' do
      selectors = [
        'a.fi-option__link',
        'span.fi-option__field--status',
        'span.fi-option__field--collection'
      ]
      within("article.document[data-document-id=\"#{electronic_journal_bib}\"] .fi-options") do
        selectors.each { |selector| expect(page).to have_selector(selector) }
      end
    end

    it 'links to a creator facet search' do
      within("article.document[data-document-id=\"#{print_monograph_bib}\"]") do
        expect(page).to have_link('Bleier, Ruth, 1923-',
                                  href: search_catalog_path({ 'f[creator_facet][]': 'Bleier, Ruth, 1923-' }))
      end
    end
  end

  context 'with a search that matches nothing' do
    before { visit search_catalog_path(params: { q: 'xyzzy', search_field: 'all_fields' }) }

    it 'says so and offers where else to look' do
      expect(page).to have_css 'h1', text: I18n.t('blacklight.search.zero_results.title')
      expect(page).to have_link I18n.t('home.resources.items.articles.heading')
    end

    it 'leaves out the search aside' do
      expect(page).to have_no_css 'aside.fi-search-aside'
    end
  end

  context 'with search term' do
    before do
      stub_summon_search_success(query: 'nature', fixture: 'book.json')
      visit search_catalog_path(params: { q: 'nature', search_field: 'all_fields' })
    end

    it 'displays one search result' do
      expect(page).to have_selector 'article.document', count: 1
    end

    it 'previews the search in Articles+ in the search aside' do
      within('aside.fi-search-aside') do
        expect(page).to have_text I18n.t('search_aside.articles.heading')
        expect(page).to have_link I18n.t('search_aside.articles.all_results')
      end
    end

    it 'explains Articles+ from the aside' do
      click_on I18n.t('search_aside.articles.about_label')
      expect(page).to have_text I18n.t('search_aside.articles.about')
      expect(page).to have_link I18n.t('search_aside.articles.about_guide')
    end

    it 'counts the Articles+ results in the aside heading' do
      within('aside.fi-search-aside summary') { expect(page).to have_text '28M' }
    end

    it 'hides the search aside from the toolbar' do
      click_on I18n.t('search_aside.heading')
      expect(page).to have_no_text I18n.t('search_aside.articles.heading')
    end

    it 'brings the search aside back' do
      click_on I18n.t('search_aside.heading')
      click_on I18n.t('search_aside.heading')
      expect(page).to have_text I18n.t('search_aside.articles.heading')
    end

    it 'keeps the search aside hidden on the next search' do
      click_on I18n.t('search_aside.heading')
      visit search_catalog_path(params: { q: 'nature', search_field: 'all_fields' })
      expect(page).to have_no_text I18n.t('search_aside.articles.heading')
    end

    context 'when the screen is too narrow for a third column' do
      before { page.driver.resize(800, 900) }

      after { page.driver.resize(1600, 1200) }

      it 'opens the search aside as a panel from the toolbar' do
        expect(page).to have_no_text I18n.t('search_aside.articles.heading')
        click_on I18n.t('search_aside.heading')
        expect(page).to have_text I18n.t('search_aside.articles.heading')
      end
    end
  end

  context 'when selecting the Database format facet' do
    include_context 'with electronic database record'

    before { visit search_catalog_path(params: params) }

    context 'when using the regular facet' do
      let(:params) { { f: { format_facet: [PennMARC::Database::DATABASES_FACET_VALUE] } } }

      it 'shows the database-specific facets' do
        within '#facets' do
          expect(page).to have_text I18n.t('facets.databases.category')
          expect(page).to have_text I18n.t('facets.databases.subject')
        end
      end
    end

    context 'when using the advanced search facet' do
      let(:params) { { f_inclusive: { format_facet: [PennMARC::Database::DATABASES_FACET_VALUE] } } }

      it 'shows the database-specific facets' do
        within '#facets' do
          expect(page).to have_text I18n.t('facets.databases.category')
          expect(page).to have_text I18n.t('facets.databases.subject')
        end
      end
    end
  end
end
