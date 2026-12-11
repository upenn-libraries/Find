# frozen_string_literal: true

describe Fulfillment::FrameComponent, type: :components do
  subject(:rendered) { render_inline(described_class.new(form_params: form_params, **options)) }

  let(:form_params) do
    { mms_id: '9913203433503681', holding_id: '1234', host_record_id: nil, location_code: 'scrare' }
  end
  let(:options) { {} }

  it 'renders a lazy fulfillment form frame with correct attributes' do
    expect(rendered).to have_selector('turbo-frame#form_frame[loading="lazy"][src*="9913203433503681"]', visible: :all)
  end

  it 'renders placeholder skeleton content before the frame loads' do
    expect(rendered).to have_selector('.placeholder')
    expect(rendered).to have_selector('.fi-skeleton__button')
  end

  it 'does not render a button before the frame loads' do
    expect(rendered).to have_no_button
  end

  context 'with a button label' do
    let(:options) { { button_label: 'Request an appointment' } }

    it 'renders a disabled button in place of the skeleton' do
      expect(rendered).to have_button 'Request an appointment', disabled: true
      expect(rendered).to have_no_selector('.placeholder')
    end
  end

  context 'with a holding with more than one item' do
    let(:options) { { items: '2' } }

    it 'renders the skeleton of the item select' do
      expect(rendered).to have_selector('.fi-skeleton__select')
      expect(rendered).to have_no_selector('.fi-skeleton__button')
    end
  end
end
