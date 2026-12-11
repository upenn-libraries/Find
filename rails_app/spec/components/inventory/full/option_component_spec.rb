# frozen_string_literal: true

describe Inventory::Full::OptionComponent, type: :components do
  let(:component) { described_class.new(entry: entry, open: false) }
  let(:entry) { build(:physical_entry, :multiple_items) }

  describe '#classes' do
    it 'includes the available class for an available physical entry' do
      expect(component.classes).to include 'fi-inventory__availability--easy'
    end

    context 'with an unavailable physical entry' do
      let(:entry) { build(:physical_entry, :multiple_items, availability: Inventory::Constants::UNAVAILABLE) }

      it 'includes the unavailable class' do
        expect(component.classes).to include 'fi-inventory__availability--difficult'
      end
    end

    context 'with a physical entry with any other status' do
      let(:entry) { build(:physical_entry, :multiple_items, availability: Inventory::Constants::CHECK_HOLDINGS) }

      it 'includes the default class' do
        expect(component.classes).to include 'fi-inventory__availability'
      end
    end

    context 'with an available electronic entry' do
      let(:entry) { build(:electronic_entry) }

      it 'includes the available class' do
        expect(component.classes).to include 'fi-inventory__availability--easy'
      end
    end

    context 'with an unavailable electronic entry' do
      let(:entry) { build(:electronic_entry, activation_status: Inventory::Constants::ELEC_UNAVAILABLE) }

      it 'includes the unavailable class' do
        expect(component.classes).to include 'fi-inventory__availability--difficult'
      end
    end
  end

  describe 'rendering' do
    subject(:rendered) { render_inline(component) }

    it 'renders the location as the heading' do
      expect(rendered).to have_selector 'h3', text: entry.human_readable_location
    end

    it 'renders the status, call number and holdings in the summary' do
      expect(rendered).to have_selector(
        'summary', text: "#{entry.human_readable_status} · #{entry.description} · #{entry.coverage_statement}",
                   normalize_ws: true
      )
    end

    it 'renders the details closed' do
      expect(rendered).to have_no_selector 'details[open]'
    end

    it 'renders the log in link as the action' do
      expect(rendered).to have_link I18n.t('requests.form.log_in_to_request_item'), visible: :all
    end

    context 'without holdings information' do
      let(:entry) { build(:physical_entry, :multiple_items, holding_info: nil, non_available_items: '1') }

      it 'renders the number of copies available in the summary' do
        expect(rendered).to have_selector 'summary', text: I18n.t('inventory.copies_available', available: 1, count: 2)
      end
    end

    context 'with an offsite location' do
      let(:entry) do
        build(:physical_entry, :multiple_items, library_code: Settings.fulfillment.restricted_libraries.libra)
      end

      it 'renders the offsite location label as the heading' do
        expect(rendered).to have_selector(
          'h3', text: I18n.t('inventory.location_modifiers.offsite', location: entry.human_readable_location)
        )
      end
    end

    context 'with an electronic entry' do
      let(:entry) { build(:electronic_entry) }

      it 'renders the description as the heading' do
        expect(rendered).to have_selector 'h3', text: entry.description
      end

      it 'renders the status and coverage in the summary' do
        expect(rendered).to have_selector(
          'summary', text: "#{entry.human_readable_status} · #{entry.coverage_statement}", normalize_ws: true
        )
      end
    end

    context 'when open' do
      let(:component) { described_class.new(entry: entry, open: true) }

      it 'renders the details open' do
        expect(rendered).to have_selector 'details[open]'
      end
    end
  end
end
