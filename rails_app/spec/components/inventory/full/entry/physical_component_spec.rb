# frozen_string_literal: true

describe Inventory::Full::Entry::PhysicalComponent, type: :components do
  subject(:rendered) { render_inline(described_class.new(entry: entry)) }

  context 'with a standard location' do
    let(:entry) { create(:physical_entry, :multiple_items) }

    it 'renders the status and its description' do
      expect(rendered).to have_text entry.human_readable_status
      expect(rendered).to have_text entry.human_readable_status_description
    end

    it 'renders no access note' do
      expect(rendered).to have_no_text I18n.t('requests.form.options.access_label')
    end

    it 'renders the call number' do
      expect(rendered).to have_text entry.description
    end

    it 'renders the location' do
      expect(rendered).to have_text entry.human_readable_location
    end

    it 'does not render the request action' do
      expect(rendered).to have_no_text I18n.t('requests.form.request_item')
      expect(rendered).to have_no_link I18n.t('requests.form.log_in_to_request_item')
    end
  end

  context 'with an Archives location' do
    let(:entry) do
      create(:physical_entry, :multiple_items, library_code: Settings.fulfillment.restricted_libraries.archives)
    end

    it 'renders the visit and contact links as the access note' do
      expect(rendered).to have_link 'Plan a visit', href: I18n.t('urls.requesting_info.archives_visit')
      expect(rendered).to have_link 'contact the Archives', href: I18n.t('urls.requesting_info.archives_contact')
    end
  end

  context 'with an Aeon location' do
    let(:entry) { create(:physical_entry, :multiple_items, location_code: 'scrare') }

    it 'renders no access note' do
      expect(rendered).to have_no_text I18n.t('requests.form.options.access_label')
    end
  end
end
