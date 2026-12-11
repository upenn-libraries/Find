# frozen_string_literal: true

describe Account::ShelfRecordComponent, type: :components do
  let(:rendered) { render_inline(described_class.new(entries: entries, mms_id: '123')) }

  context 'with nothing on the shelf for the record' do
    let(:entries) { [] }

    it 'renders an empty frame' do
      expect(rendered.css('turbo-frame#shelf_record_123').text).to be_blank
    end
  end

  context 'with a loan' do
    let(:entries) { [create(:ils_loan)] }

    it 'says it is borrowed' do
      expect(rendered).to have_text I18n.t('account.shelf.record.borrowed')
    end

    it 'links to the entry' do
      entry = entries.first
      expect(rendered).to have_link I18n.t('account.shelf.record.link'),
                                    href: request_path(entry.system, entry.type, entry.id)
    end
  end

  context 'with a hold and a loan' do
    let(:entries) { [create(:ils_hold), create(:ils_loan)] }

    it 'says it is requested' do
      expect(rendered).to have_text I18n.t('account.shelf.record.requested')
    end

    it 'links to the shelf' do
      expect(rendered).to have_link I18n.t('account.shelf.record.link'), href: requests_path
    end
  end
end
