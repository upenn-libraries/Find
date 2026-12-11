# frozen_string_literal: true

require 'system_helper'

describe 'Catalog Show Page' do
  include FixtureHelpers
  include_context 'with empty hathi response'

  context 'when the Alma API calls time out' do
    include_context 'with electronic database record having a resource link entry but fails to retrieve Alma holdings'

    before do
      visit solr_document_path(electronic_db_bib)
    end

    it 'renders the page with appropriate message' do
      expect(page).to have_text I18n.t('inventory.incomplete_inventory')
    end

    it 'still shows any resource link holdings' do
      expect(page).to have_link 'View online', href: 'http://hdl.library.upenn.edu/1017/126017'
    end
  end

  context 'when interacting with show tools' do
    include_context 'with electronic journal record with 4 electronic entries'

    let(:mms_id) { electronic_journal_bib }

    before { visit solr_document_path(mms_id) }

    context 'when a user is signed in' do
      let(:user) { create(:user) }

      before do
        # The record page loads the user's shelf entries for the record
        allow(Shelf::Service).to receive(:new).with(user.uid).and_return(instance_double(Shelf::Service, find_all: []))
        login_as user
        visit solr_document_path(mms_id)
      end

      it 'properly sends an email' do
        expect {
          click_on I18n.t('blacklight.tools.email')
          fill_in :to, with: 'patron@upenn.edu'
          click_on I18n.t('blacklight.email.form.submit')
        }.to change(ActionMailer::Base.deliveries, :count).by(1)
      end
    end
  end

  context 'when viewing inventory options' do
    include_context 'with print monograph record with 2 physical entries'

    before do
      # The status of an unavailable holding is refined by its first item
      allow(Alma::BibItem).to receive(:find).and_return(instance_double(Alma::BibItemSet, items: []))
      visit(solr_document_path(print_monograph_bib))
    end

    it 'applies the correct class when holding is available' do
      expect(page).to have_css('details.fi-inventory__availability--easy')
    end

    context 'when holdings have an availability status other than "available"' do
      include_context 'with print monograph record with 2 physical entries' do
        let(:print_monograph_entries) do
          [create(:physical_entry, mms_id: print_monograph_bib, availability: 'unavailable', holding_id: '1234',
                                   call_number: 'Oversize QL937 B646 1961', holding_info: 'first copy',
                                   location_code: 'veteresov', inventory_type: 'physical'),
           create(:physical_entry, mms_id: print_monograph_bib, availability: 'check holdings', holding_id: '5678',
                                   call_number: 'Oversize QL937 B646 1961 copy 2', holding_info: 'second copy',
                                   location_code: 'veteresov', inventory_type: 'physical')]
        end
      end

      it 'applies the correct class when availability status is "unavailable"' do
        expect(page).to have_css('details.fi-inventory__availability--difficult')
      end

      it 'applies the correct class when availability status is "check holdings"' do
        expect(page).to have_css('details.fi-inventory__availability')
      end
    end
  end

  context 'when linking to a facet search' do
    context 'when no matching facet is found' do
      include_context 'with print monograph record with 2 physical entries'

      before do
        CatalogController.configure_blacklight do |config|
          config.add_show_field :subject_test_show, values: ->(_, _, _) { ['Dogs.'] },
                                                    component: Catalog::FacetLinkComponent
        end

        visit(solr_document_path(print_monograph_bib))
      end

      it 'shows the display value without a link to facet search' do
        within('.pl-dl') do
          expect(page).to have_text('Dogs.')
          expect(page).not_to have_link('Dogs.')
        end
      end
    end

    context 'when viewing main creator' do
      include_context 'with print monograph record with 2 physical entries'

      before { visit(solr_document_path(print_monograph_bib)) }

      it 'links to creator facet search' do
        within('.pl-dl') do
          expect(page).to have_link('Bleier, Ruth, 1923-',
                                    href: search_catalog_path({ 'f[creator_facet][]': 'Bleier, Ruth, 1923-' }))
        end
      end
    end

    context 'when viewing subjects' do
      include_context 'with print monograph record with 2 physical entries'

      before { visit(solr_document_path(print_monograph_bib)) }

      it 'links to a subject facet search' do
        within('.pl-dl') do
          expect(page).to have_link 'Cats.', href: search_catalog_path({ 'f[subject_facet][]': 'Cats' })
          expect(page).to have_link 'Hypothalamus.', href: search_catalog_path({ 'f[subject_facet][]': 'Hypothalamus' })
        end
      end
    end

    context 'when viewing medical subjects' do
      include_context 'with print monograph record with 2 physical entries'

      before { visit(solr_document_path(print_monograph_bib)) }

      it 'links to a subject facet search' do
        expect(page).to have_css('.blacklight-subject_medical_show')
        expect(page).to have_link 'Cats.', href: search_catalog_path({ 'f[subject_facet][]': 'Cats' }), count: 2
      end
    end

    context 'when viewing contributors' do
      include_context 'with electronic database record'

      before { visit(solr_document_path(electronic_db_bib)) }

      it 'links to a creator facet search' do
        within('.pl-dl') do
          expect(page).to have_link('Geo Abstracts, Ltd.',
                                    href: search_catalog_path({ 'f[creator_facet][]': 'Geo Abstracts, Ltd' }))
        end
      end
    end

    context 'when viewing a conference' do
      include_context 'with a conference proceedings record with 1 physical holding'

      before do
        visit(solr_document_path(conference_bib))
      end

      it 'links to a creator facet search' do
        show = 'Food and Agriculture Organization of the United Nations (Conference : , 19th : 1977 : Rome, Italy)'
        facet = 'Food and Agriculture Organization of the United Nations (Conference : , 19th : Rome, Italy)'
        within('.pl-dl') do
          expect(page).to have_link(show, href: search_catalog_path({ 'f[creator_facet][]': facet }))
        end
      end
    end
  end

  context 'with an existing hathi record' do
    include_context 'with print monograph record with 2 physical entries'
    include_context 'with present hathi response'

    before do
      visit(solr_document_path(print_monograph_bib))
    end

    it 'displays link to hathi' do
      expect(page).to have_link I18n.t('inventory.hathi.main')
    end
  end
end
