# frozen_string_literal: true

describe Catalog::BookmarkComponent, type: :components do
  let(:document) { SolrDocument.new(id: '123') }
  let(:component) { described_class.new(document: document, checked: checked) }
  let(:rendered) { render_inline(component) }
  let(:bookmark_label) { rendered.at_css('button') }

  context 'when the document is not bookmarked' do
    let(:checked) { false }

    it 'names the bookmark control, for its tooltip, and leaves it unpressed' do
      expect(bookmark_label['aria-label']).to eq(I18n.t('blacklight.search.bookmarks.absent'))
      expect(bookmark_label['aria-pressed']).to eq 'false'
    end
  end

  context 'when the document is bookmarked' do
    let(:checked) { true }

    it 'keeps the same name and shows the control as pressed' do
      expect(bookmark_label['aria-label']).to eq(I18n.t('blacklight.search.bookmarks.absent'))
      expect(bookmark_label['aria-pressed']).to eq 'true'
    end
  end

  context 'when rendered as a menu item' do
    let(:checked) { false }
    let(:component) { described_class.new(document: document, checked: checked, variant: :menu_item) }

    it 'renders a labelled button without a tooltip' do
      expect(rendered).to have_button(I18n.t('blacklight.search.bookmarks.absent'))
      expect(bookmark_label['aria-label']).to be_nil
    end
  end
end
