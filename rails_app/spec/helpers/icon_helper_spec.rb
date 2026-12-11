# frozen_string_literal: true

describe IconHelper, type: :helper do
  describe '#untitled_icon' do
    let(:icon) { Capybara.string(helper.untitled_icon(:link_external, css_class: 'fi-icon--leaving')) }

    it 'renders the icon inline, hidden from assistive technology' do
      expect(icon).to have_css('svg.fi-icon.fi-icon--leaving[aria-hidden="true"] path', visible: :all)
    end

    it 'raises an error for an icon that does not exist' do
      expect { helper.untitled_icon(:nonesuch) }.to raise_error ArgumentError, /No icon named nonesuch/
    end
  end
end
