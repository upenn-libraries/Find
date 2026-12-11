# frozen_string_literal: true

describe Account::ShelfStepsComponent, type: :components do
  subject(:rendered) { render_inline(described_class.new(entry, variant: :sentence)) }

  context 'with a hold waiting to be pulled' do
    let(:entry) { create(:ils_hold, :waiting) }

    it 'says what we do next and when' do
      expect(rendered).to have_text I18n.t('account.shelf.steps.description.ils.received',
                                           turnaround: I18n.t('turnaround.pickup'))
    end
  end

  context 'with a hold being pulled' do
    let(:entry) { create(:ils_hold) }

    it 'shows the step detail' do
      expect(rendered).to have_text I18n.t('account.shelf.steps.detail.from_shelves')
    end
  end

  context 'with an Alma hold on the hold shelf' do
    let(:entry) { create(:ils_hold, data: attributes_for(:alma_hold, :on_hold_shelf)) }

    it 'names where it will be' do
      expect(rendered).to have_text I18n.t('account.shelf.steps.description.ils.ready', location: entry.pickup_location)
    end
  end

  context 'with an Alma hold on the hold shelf and no pickup location' do
    let(:entry) { create(:ils_hold, data: attributes_for(:alma_hold, :on_hold_shelf, pickup_location: nil)) }

    it 'falls back to the plain ready sentence' do
      expect(rendered).to have_text I18n.t('account.shelf.steps.description.default.ready')
    end
  end

  context 'with the full variant' do
    subject(:rendered) { render_inline(described_class.new(entry)) }

    let(:entry) { create(:ils_hold) }

    it 'lists every step on the path' do
      expect(rendered.css('li').map { |li| li.at_css('.fi-stepper__label').text })
        .to eq(entry.path.map { |step| I18n.t("account.shelf.steps.#{step.key}") })
    end

    it 'marks the current step and describes it' do
      expect(rendered.css('li[aria-current="step"]').text)
        .to include(I18n.t('account.shelf.steps.in_progress'), I18n.t('account.shelf.steps.detail.from_shelves'))
    end
  end

  context 'with a loan' do
    let(:entry) { create(:ils_loan) }

    it 'says what happens if an instructor needs it' do
      expect(rendered).to have_text I18n.t('account.shelf.steps.description.default.checked_out')
    end
  end
end
