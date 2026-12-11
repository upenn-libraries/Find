# frozen_string_literal: true

describe BreadcrumbsHelper, type: :helper do
  describe '#breadcrumb' do
    it 'adds crumbs to the trail in order' do
      helper.breadcrumb('Account', href: '/account')
      helper.breadcrumb('Bookmarks')
      expect(helper.page_breadcrumbs).to eq [{ label: 'Account', href: '/account' }, { label: 'Bookmarks', href: nil }]
    end
  end
end
