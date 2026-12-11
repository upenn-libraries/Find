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
end
