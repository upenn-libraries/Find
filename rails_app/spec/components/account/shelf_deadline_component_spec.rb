# frozen_string_literal: true

describe Account::ShelfDeadlineComponent, type: :components do
  let(:rendered) { render_inline(described_class.new(time, action: :return)) }

  context 'without a date' do
    let(:time) { nil }

    it 'renders nothing' do
      expect(rendered.to_html).to be_blank
    end
  end

  context 'with a date some days away' do
    let(:time) { 5.days.from_now }

    it 'shows the date and the days left' do
      expect(rendered).to have_text(time.strftime('%m/%d/%y'))
        .and have_text(I18n.t('account.shelf.deadline.return.days_left', count: 5))
    end
  end

  context 'with a date of today' do
    let(:time) { Time.current }

    it 'says so' do
      expect(rendered).to have_text I18n.t('account.shelf.deadline.return.today')
    end
  end

  context 'with a date of tomorrow' do
    let(:time) { 1.day.from_now }

    it 'says so' do
      expect(rendered).to have_text I18n.t('account.shelf.deadline.return.tomorrow')
    end
  end

  context 'with a date that has passed' do
    let(:time) { 2.days.ago }

    it 'says how long ago' do
      expect(rendered).to have_text I18n.t('account.shelf.deadline.return.passed', count: 2)
    end

    it 'warns' do
      expect(rendered).to have_css '.fi-deadline--danger'
    end
  end
end
