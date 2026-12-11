# frozen_string_literal: true

describe Catalog::ShowToolsComponent, type: :component do
  include ViewComponent::TestHelpers
  include ViewComponent::SystemTestHelpers

  let(:user) { nil }
  let(:variant) { :row }
  let(:document) { SolrDocument.new('field' => ['show value'], 'id' => 'test-document') }
  let(:component) { described_class.new(document: document, variant: variant) }
  let(:view_context) { vc_test_controller.view_context }

  def routes = Rails.application.routes.url_helpers

  before do
    with_controller_class(CatalogController) do
      sign_in user if user
      vc_test_controller.request.path_parameters[:controller] = 'catalog'
      vc_test_controller.instance_variable_set(:@document, document)
      allow(vc_test_controller).to receive_messages(view_context: view_context)
      allow(vc_test_controller).to receive(:render_ris_action?).and_return(true)
      allow(vc_test_controller.view_context).to receive(:ris_path).and_return('/catalog/test-document.ris')
      render_inline component
    end
  end

  shared_examples 'record tools' do
    it 'renders ris link' do
      expect(page).to have_link(I18n.t('blacklight.tools.ris'), href: '/catalog/test-document.ris')
    end

    it 'renders citation link' do
      expect(page).to have_link(I18n.t('blacklight.tools.citation'),
                                href: routes.citation_solr_document_path(document))
    end

    it 'renders staff view link' do
      expect(page).to have_link(I18n.t('blacklight.tools.staff_view'),
                                href: routes.staff_view_solr_document_path(document))
    end

    context 'with a logged in user' do
      let(:user) { create(:user) }

      it 'renders link to email record' do
        expect(page).to have_link(I18n.t('blacklight.tools.email'), href: routes.email_solr_document_path(document))
      end
    end

    context 'without a logged in user' do
      it 'renders link to login' do
        expect(page).to have_link(I18n.t('blacklight.tools.login_for_email'),
                                  href: routes.login_path(id: document.id))
      end
    end
  end

  context 'when rendered as a row' do
    include_examples 'record tools'

    it 'renders a labelled toolbar' do
      expect(page).to have_css("[role='toolbar'][aria-label='#{I18n.t('blacklight.tools.title')}']")
    end

    it 'does not render a menu button' do
      expect(page).to have_no_css('button[data-bs-toggle="dropdown"]')
    end

    it 'leaves the bookmark out' do
      expect(page).to have_no_button(I18n.t('blacklight.search.bookmarks.absent'))
    end
  end

  context 'when rendered as a menu' do
    let(:variant) { :menu }

    include_examples 'record tools'

    it 'renders the menu button' do
      expect(page).to have_css("button[data-bs-toggle='dropdown'][aria-label='#{I18n.t('blacklight.tools.title')}']")
    end

    it 'renders the tools as menu items' do
      expect(page).to have_css('.dropdown-menu a.dropdown-item', text: I18n.t('blacklight.tools.citation'))
    end

    it 'renders the bookmark toggle in the menu' do
      within "form.bookmark-toggle[action='#{routes.bookmark_path(document)}']" do
        expect(page).to have_button(I18n.t('blacklight.search.bookmarks.absent'), class: 'dropdown-item')
      end
    end
  end
end
