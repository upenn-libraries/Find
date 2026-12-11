# frozen_string_literal: true

describe LayoutHelper, type: :helper do
  describe '#page_intro' do
    let(:intro) { Capybara.string(helper.content_for(:page_intro)) }

    it 'sets the heading and lede for the layout' do
      helper.page_intro('Bookmarks', 'Records you saved.')
      expect(intro).to have_css('h1', text: 'Bookmarks')
      expect(intro).to have_text('Records you saved.')
    end

    it 'leaves out the lede when there is none' do
      helper.page_intro('Bookmarks')
      expect(intro).to have_no_css('p')
    end
  end
end
