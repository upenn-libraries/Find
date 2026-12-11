# frozen_string_literal: true

describe Inventory::List::Entry::Physical do
  let(:mms_id) { '9979338417503681' }
  let(:entry) do
    create(
      :physical_entry,
      mms_id: mms_id,
      holding_id: '22810131440003681',
      holding_info: 'v1',
      total_items: '1',
      availability: Inventory::Constants::UNAVAILABLE
    )
  end
  let(:requested) { false }
  let(:item_data) do
    {
      'policy' => { 'value' => 'book/seria', 'desc' => 'Non-circ' },
      'physical_material_type' => { 'desc' => 'Book' },
      'requested' => requested
    }.compact
  end
  let(:items) do
    [Alma::BibItem.new('item_data' => item_data)]
  end

  def stub_alma_items(mms_id:, items:)
    bib_item_set = instance_double(Alma::BibItemSet, items: items)
    allow(Alma::BibItem).to receive(:find).with(mms_id, any_args).and_return(bib_item_set)
  end

  before do
    stub_alma_items(mms_id: mms_id, items: items)
  end

  describe '#status' do
    it 'returns expected status' do
      expect(entry.status).to eq Inventory::Constants::UNAVAILABLE
    end

    context 'when the only item is requested' do
      let(:requested) { true }
      let(:entry) { create(:physical_entry, :single_item, :available, mms_id: mms_id) }

      it 'returns unavailable' do
        expect(entry.status).to eq Inventory::Constants::UNAVAILABLE
      end
    end

    context 'when one item is requested but others exist' do
      let(:requested) { true }
      let(:entry) { create(:physical_entry, :multiple_items, :available, mms_id: mms_id) }

      it 'returns available' do
        expect(entry.status).to eq Inventory::Constants::AVAILABLE
      end
    end
  end

  describe '#human_readable_status' do
    it 'returns expected human_readable_status' do
      expect(entry.human_readable_status).to eq I18n.t('alma.availability.physical.unavailable.label')
    end

    context 'when the first item is on loan' do
      let(:item_data) { super().merge('process_type' => { 'value' => 'LOAN', 'desc' => 'Loan' }) }

      it 'returns the checked out label' do
        expect(entry.human_readable_status).to eq I18n.t('alma.availability.physical.unavailable.checked_out.label')
      end
    end
  end

  describe '#human_readable_status_description' do
    context 'when the first item is on loan with a due date' do
      let(:item_data) do
        super().merge('process_type' => { 'value' => 'LOAN', 'desc' => 'Loan' }, 'due_date' => '2026-12-12T17:00:00Z')
      end

      it 'includes the due date' do
        expect(entry.human_readable_status_description).to include 'Due back 12/12/26'
      end
    end

    context 'when the first item is missing' do
      let(:item_data) { super().merge('process_type' => { 'value' => 'MISSING', 'desc' => 'Missing' }) }

      it 'returns the missing description' do
        expect(entry.human_readable_status_description)
          .to eq I18n.t('alma.availability.physical.unavailable.missing.description')
      end
    end
  end

  describe '#reserve?' do
    it 'is false for a circulating policy' do
      expect(entry).not_to be_reserve
    end

    context 'when the only item is on reserve' do
      let(:entry) { create(:physical_entry, :single_item, :available, mms_id: mms_id) }
      let(:item_data) { super().merge('policy' => { 'value' => Settings.fulfillment.policies.reserve }) }

      it 'is true' do
        expect(entry).to be_reserve
      end

      it 'labels the status as course reserve' do
        expect(entry.human_readable_status).to eq I18n.t('alma.availability.physical.unavailable.reserve.label')
      end
    end
  end

  describe '#in_person_only?' do
    it 'is false for a circulating policy' do
      expect(entry).not_to be_in_person_only
    end

    context 'when the only item is non-circulating' do
      let(:entry) { create(:physical_entry, :single_item, :available, mms_id: mms_id) }
      let(:item_data) { super().merge('policy' => { 'value' => Settings.fulfillment.policies.non_circ }) }

      it 'is true' do
        expect(entry).to be_in_person_only
      end
    end

    context 'when the only item is in place and its due date policy is not loanable' do
      let(:entry) { create(:physical_entry, :single_item, :available, mms_id: mms_id) }
      let(:item_data) { super().merge('due_date_policy' => Settings.fulfillment.due_date_policy.not_loanable) }

      it 'is true' do
        expect(entry).to be_in_person_only
      end

      it 'labels the status in person only' do
        expect(entry.human_readable_status).to eq I18n.t('alma.availability.physical.available.in_house.label')
      end
    end

    context 'when the only item is out and its due date policy is not loanable' do
      let(:item_data) { super().merge('due_date_policy' => Settings.fulfillment.due_date_policy.not_loanable) }

      it 'is false, since an ILL request can be made' do
        expect(entry).not_to be_in_person_only
      end
    end
  end

  describe '#policy' do
    it 'returns expected policy' do
      expect(entry.policy).to eq 'Non-circ'
    end
  end

  describe '#format' do
    it 'returns the expected format' do
      expect(entry.format).to eq 'Book'
    end
  end

  describe '#coverage_statement' do
    it 'returns expected value' do
      expect(entry.coverage_statement).to eq 'v1'
    end
  end

  describe '#count' do
    it 'returns the total item count' do
      expect(entry.count).to eq '1'
    end
  end

  describe '#available_count' do
    it 'returns the number of items when none are unavailable' do
      expect(entry.available_count).to eq 1
    end

    it 'subtracts the unavailable items' do
      entry = create(:physical_entry, mms_id: mms_id, total_items: '3', non_available_items: '2')
      expect(entry.available_count).to eq 1
    end
  end

  describe '#status_key' do
    it 'returns the general status of an unavailable entry with no more specific status' do
      expect(entry.status_key).to eq :unavailable
    end

    it 'returns the specific status of an available entry' do
      entry = create(:physical_entry, :multiple_items, :available, mms_id: mms_id)
      expect(entry.status_key).to eq :circulates
    end
  end

  describe '#id' do
    it 'returns the expected id' do
      expect(entry.id).to eq '22810131440003681'
    end
  end

  describe '#description' do
    it 'returns expected description' do
      expect(entry.description).to eq entry.data[:call_number]
    end

    context 'when Alma writes a dash for no call number' do
      let(:entry) { create(:physical_entry, :single_item, :available, mms_id: mms_id, call_number: '-') }

      it 'returns nil' do
        expect(entry.description).to be_nil
      end

      it 'returns a status description that does not mention the call number' do
        expect(entry.human_readable_status_description)
          .to eq I18n.t('alma.availability.physical.available.circulates.description_no_call_number')
      end
    end
  end

  describe '#href' do
    it 'returns the expected path' do
      expect(entry.href).to eq(
        Rails.application.routes.url_helpers.solr_document_path(
          mms_id,
          hld_id: entry.id
        )
      )
    end
  end

  describe '#human_readable_location' do
    it 'returns mapped location name' do
      location_code = entry.data[:location_code].to_sym
      expect(entry.human_readable_location)
        .to eq Mappings.locations[location_code][:display]
    end

    context 'with a location override' do
      let(:entry) do
        build(
          :physical_entry,
          location_code: 'vanp',
          call_number: 'ML3534 .D85 1984',
          call_number_type: PennMARC::Classification::LOC_CALL_NUMBER_TYPE
        )
      end

      it 'returns the override location name' do
        expect(entry.human_readable_location)
          .to eq Mappings.location_overrides[:albrecht][:specific_location]
      end
    end
  end

  describe '#location' do
    it 'returns an Inventory::Location' do
      expect(entry.location).to be_a Inventory::Location
    end

    it 'has the expected location code' do
      expect(entry.location.code).to eq entry.data[:location_code]
    end
  end

  describe 'type predicates' do
    it 'is physical' do
      expect(entry).to be_physical
    end

    it 'is not electronic' do
      expect(entry).not_to be_electronic
    end

    it 'is not a resource link' do
      expect(entry).not_to be_resource_link
    end
  end

  context 'when the Alma API raises an error' do
    before do
      allow(Alma::BibItem).to receive(:find).and_raise(StandardError)
    end

    describe '#status' do
      it 'returns unavailable' do
        expect(entry.status).to eq Inventory::Constants::UNAVAILABLE
      end
    end

    describe '#policy' do
      it 'returns nil' do
        expect(entry.policy).to be_nil
      end
    end

    describe '#format' do
      it 'returns nil' do
        expect(entry.format).to be_nil
      end
    end

    describe '#human_readable_status' do
      it 'falls back to not on shelf' do
        expect(entry.human_readable_status).to eq I18n.t('alma.availability.physical.unavailable.label')
      end
    end
  end
end
