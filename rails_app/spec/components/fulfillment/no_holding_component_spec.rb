# frozen_string_literal: true

describe Fulfillment::NoHoldingComponent, type: :components do
  subject(:rendered) { render_inline(described_class.new) }

  it 'renders the message in the form frame' do
    expect(rendered).to have_selector 'turbo-frame#form_frame', text: "We can't request this copy online right now."
  end

  it 'links to the help page' do
    expect(rendered).to have_link 'Ask us', href: I18n.t('urls.help.ask')
  end
end
