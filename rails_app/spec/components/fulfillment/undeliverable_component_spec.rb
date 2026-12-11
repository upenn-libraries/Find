# frozen_string_literal: true

describe Fulfillment::UndeliverableComponent, type: :components do
  subject(:rendered) { render_inline(described_class.new(options_set: options_set, single_item: single_item)) }

  let(:options_set) { Fulfillment::OptionsSet.new(item: item, user: build(:user)) }
  let(:item) { build(:item, :non_circ) }
  let(:single_item) { false }

  context 'with one of several items for on-site use' do
    it 'renders the on-site message' do
      expect(rendered).to have_text I18n.t('requests.form.options.onsite.info', library: item.location.library_name)
    end
  end

  context 'with the only item for on-site use' do
    let(:single_item) { true }

    it 'does not render the on-site message' do
      expect(rendered).to have_no_text I18n.t('requests.form.options.onsite.info', library: item.location.library_name)
    end
  end

  context 'with the only item at reference' do
    let(:item) { build(:item, :at_reference) }
    let(:single_item) { true }

    it 'does not render the reference message' do
      expect(rendered).to have_no_text I18n.t('requests.form.options.reference.info',
                                              library: item.location.library_name)
    end
  end
end
