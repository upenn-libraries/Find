# frozen_string_literal: true

describe Inventory::Full::Entry::ActionComponent, type: :components do
  subject(:rendered) { render_inline(described_class.new(entry: entry, user: user)) }

  let(:user) { nil }
  let(:entry) { create(:physical_entry) }

  # These depend on item data from the Alma API
  before do
    allow(entry).to receive_messages(reserve?: false, in_person_only?: false) if entry.physical?
  end

  context 'with an Aeon entry' do
    let(:entry) do
      create(:physical_entry, mms_id: '9913203433503681', holding_id: '1234', location_code: 'scrare')
    end

    it 'renders the fulfillment frame with a disabled appointment button as its placeholder' do
      expect(rendered).to have_selector("turbo-frame#form_frame[src*='#{fulfillment_form_path}']", visible: :all)
      expect(rendered).to have_button I18n.t('requests.form.buttons.aeon'), disabled: true
    end

    it 'does not render a request disclosure' do
      expect(rendered).to have_no_selector('details.fi-fulfillment')
    end
  end

  context 'with an unauthenticated user on a standard location' do
    it 'renders a log in link' do
      expect(rendered).to have_link I18n.t('requests.form.log_in_to_request_item'), href: login_path
    end

    it 'does not mention partner libraries' do
      expect(rendered).to have_no_text I18n.t('requests.form.log_in_route')
    end

    it 'does not render the fulfillment frame' do
      expect(rendered).to have_no_selector('turbo-frame#form_frame', visible: :all)
    end
  end

  context 'with an authenticated user on a standard location' do
    let(:user) { build(:user) }

    it 'renders the request disclosure with the request verb' do
      expect(rendered).to have_selector('details.fi-fulfillment > summary.pl-button--success',
                                        text: I18n.t('requests.form.request_item'))
    end

    it 'renders the fulfillment frame inside the disclosure' do
      expect(rendered).to have_selector(
        "details.fi-fulfillment turbo-frame#form_frame[src*='#{fulfillment_form_path}']", visible: :all
      )
    end
  end

  context 'with an authenticated user and an unavailable entry' do
    let(:user) { build(:user) }
    let(:entry) { create(:physical_entry, availability: Inventory::Constants::UNAVAILABLE) }

    it 'renders the request disclosure' do
      expect(rendered).to have_selector('details.fi-fulfillment > summary', text: I18n.t('requests.form.request_item'))
    end
  end

  context 'with an unauthenticated user and an unavailable entry' do
    let(:entry) { create(:physical_entry, availability: Inventory::Constants::UNAVAILABLE) }

    it 'renders a log in link and mentions partner libraries' do
      expect(rendered).to have_link I18n.t('requests.form.log_in_to_request_item'), href: login_path
      expect(rendered).to have_text I18n.t('requests.form.log_in_route')
    end
  end

  context 'with an available electronic entry' do
    let(:entry) { create(:electronic_entry) }

    it 'links to the online resource' do
      expect(rendered).to have_link I18n.t('inventory.online_cta'), href: entry.href
    end
  end

  context 'with an unavailable electronic entry' do
    let(:entry) { create(:electronic_entry, activation_status: Inventory::Constants::ELEC_UNAVAILABLE) }

    it 'links to the ILL request form instead of the online resource' do
      expect(rendered).to have_link I18n.t('requests.form.request_item'), href: ill_new_request_path
      expect(rendered).to have_no_link I18n.t('inventory.online_cta')
    end
  end

  context 'with an Archives location' do
    let(:entry) { create(:physical_entry, library_code: Settings.fulfillment.restricted_libraries.archives) }

    it 'renders no action' do
      expect(rendered.to_html.strip).to be_empty
    end
  end

  context 'with an HSP location' do
    let(:entry) { create(:physical_entry, library_code: Settings.fulfillment.restricted_libraries.hsp) }

    it 'renders the appointment link without a request disclosure' do
      expect(rendered).to have_link I18n.t('requests.form.buttons.hsp'),
                                    href: I18n.t('urls.requesting_info.hsp_appointment')
      expect(rendered).to have_no_selector('details.fi-fulfillment')
    end
  end

  context 'with a single item on course reserve' do
    let(:user) { build(:user) }

    before { allow(entry).to receive(:reserve?).and_return(true) }

    it 'renders no action' do
      expect(rendered.to_html.strip).to be_empty
    end
  end

  context 'with a single item for in-person use and an authenticated user' do
    let(:user) { build(:user) }

    before { allow(entry).to receive(:in_person_only?).and_return(true) }

    it 'renders the fulfillment frame without a disclosure' do
      expect(rendered).to have_selector("turbo-frame#form_frame[src*='#{fulfillment_form_path}']", visible: :all)
      expect(rendered).to have_no_selector('details.fi-fulfillment')
    end
  end

  context 'with a single item for in-person use and an unauthenticated user' do
    before { allow(entry).to receive(:in_person_only?).and_return(true) }

    it 'renders a log in link' do
      expect(rendered).to have_link I18n.t('requests.form.log_in_to_request_item'), href: login_path
    end
  end
end
