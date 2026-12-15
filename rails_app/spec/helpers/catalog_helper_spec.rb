# frozen_string_literal: true

describe CatalogHelper, type: :helper do
  describe '#marc_tag' do
    it 'links a standard MARC field to its definition' do
      expect(Capybara.string(helper.marc_tag('245')))
        .to have_link('245', href: I18n.t('urls.marc.field', tag: '245'), title: I18n.t('marc.fields.245'))
    end

    it 'does not link a local field' do
      expect(Capybara.string(helper.marc_tag('999'))).to have_no_link('999')
    end
  end

  describe '#search_aside_hidden?' do
    it 'is false without a cookie' do
      expect(helper.search_aside_hidden?).to be false
    end

    it 'is true when the cookie says the aside is not expanded' do
      helper.request.cookies['pennlibs-search-aside'] = { expanded: false }.to_json
      expect(helper.search_aside_hidden?).to be true
    end

    it 'is false when the cookie cannot be read' do
      helper.request.cookies['pennlibs-search-aside'] = 'hidden'
      expect(helper.search_aside_hidden?).to be false
    end
  end

  describe '#search_aside_detail_expanded?' do
    it 'is true without a cookie' do
      expect(helper.search_aside_detail_expanded?('articles-plus')).to be true
    end

    it 'is false for a section the cookie lists as collapsed' do
      helper.request.cookies['pennlibs-search-aside'] = { details: { 'articles-plus' => false } }.to_json
      expect(helper.search_aside_detail_expanded?('articles-plus')).to be false
    end

    it 'is true for a section the cookie does not list' do
      helper.request.cookies['pennlibs-search-aside'] = { details: { 'articles-plus' => false } }.to_json
      expect(helper.search_aside_detail_expanded?('guides')).to be true
    end
  end
end
