# frozen_string_literal: true

describe Inventory::List::Entry::Physical::Status do
  shared_examples 'returns expected translation values for' do |value|
    context 'when available' do
      let(:namespace) { %i[alma availability physical available] }

      context 'with an offsite location' do
        subject(:status) { create(:physical_entry_status, :offsite) }

        it 'returns expected translation values' do
          expect(status.send(value)).to eql I18n.t([:offsite, value].join('.'), scope: namespace)
        end
      end

      context 'with an Aeon location' do
        subject(:status) { create(:physical_entry_status, :aeon_onsite) }

        it 'returns expected translation' do
          expect(status.send(value)).to eql I18n.t([:appointment, value].join('.'), scope: namespace)
        end
      end

      context 'with an offsite Aeon location' do
        subject(:status) { create(:physical_entry_status, :aeon_offsite) }

        it 'returns expected translation' do
          expect(status.send(value)).to eql I18n.t([:offsite_appointment, value].join('.'),
                                                   scope: namespace)
        end
      end

      context 'with an Archives location' do
        subject(:status) { create(:physical_entry_status, :unrequestable) }

        it 'returns expected translation' do
          expect(status.send(value)).to eql I18n.t([:unrequestable, value].join('.'), scope: namespace)
        end
      end

      context 'with an HSP location' do
        subject(:status) { create(:physical_entry_status, :hsp) }

        it 'returns the appointment wording for the Historical Society' do
          expect(status.send(value)).to eql I18n.t([:hsp, value].join('.'), scope: namespace)
        end
      end

      context 'with a circulating location' do
        subject(:status) { create(:physical_entry_status) }

        it 'returns expected translation' do
          expect(status.send(value)).to eql I18n.t([:circulates, value].join('.'), scope: namespace)
        end
      end

      context 'with a circulating location and the only item on reserve' do
        subject(:status) { create(:physical_entry_status, :reserve) }

        it 'returns the course reserve value' do
          expect(status.send(value)).to eql I18n.t([:reserve, value].join('.'), scope: namespace,
                                                                                library: status.location.library_name)
        end
      end

      context 'with a circulating location and the only item at reference' do
        subject(:status) { create(:physical_entry_status, :reference) }

        it 'returns the reference value' do
          expect(status.send(value)).to eql I18n.t([:reference, value].join('.'), scope: namespace,
                                                                                  library: status.location.library_name)
        end
      end

      context 'with a circulating location and a non-circulating only item' do
        subject(:status) { create(:physical_entry_status, :non_circ) }

        it 'returns the in-house value' do
          expect(status.send(value)).to eql I18n.t([:in_house, value].join('.'), scope: namespace,
                                                                                 library: status.location.library_name)
        end
      end

      context 'with a circulating location and an only item that is not loanable' do
        subject(:status) { create(:physical_entry_status, :not_loanable) }

        it 'returns the in-house value' do
          expect(status.send(value)).to eql I18n.t([:in_house, value].join('.'), scope: namespace,
                                                                                 library: status.location.library_name)
        end
      end

      context 'with a reserve item that is one of several' do
        subject(:status) { create(:physical_entry_status, :reserve, single_item: false) }

        it 'returns the circulating value' do
          expect(status.send(value)).to eql I18n.t([:circulates, value].join('.'), scope: namespace)
        end
      end

      context 'with an Aeon location and the only item on reserve' do
        subject(:status) { create(:physical_entry_status, :aeon_onsite, :reserve) }

        it 'keeps the appointment value' do
          expect(status.send(value)).to eql I18n.t([:appointment, value].join('.'), scope: namespace)
        end
      end
    end

    context 'when check_holdings' do
      let(:namespace) { %i[alma availability physical check_holdings] }

      context 'with an aeon location' do
        subject(:status) { create(:physical_entry_status, :check_holdings, :aeon_onsite) }

        it 'returns expected translation' do
          expect(status.send(value)).to eql I18n.t([:appointment, value].join('.'), scope: namespace)
        end
      end

      context 'with a non-aeon location' do
        subject(:status) { create(:physical_entry_status, :check_holdings) }

        it 'returns expected translation' do
          expect(status.send(value)).to eql I18n.t([:mixed_availability, value].join('.'),
                                                   scope: namespace)
        end
      end
    end

    context 'when unavailable' do
      let(:namespace) { %i[alma availability physical unavailable] }

      context 'with an Aeon location' do
        subject(:status) { create(:physical_entry_status, :unavailable, :aeon_onsite) }

        it 'returns expected translation' do
          expect(status.send(value)).to eql I18n.t([:appointment, value].join('.'), scope: namespace)
        end
      end

      context 'with a non-Aeon location' do
        subject(:status) { create(:physical_entry_status, :unavailable) }

        it 'returns expected translation value' do
          expect(status.send(value)).to eql I18n.t(value, scope: namespace)
        end
      end

      context 'with a non-Aeon location and an item in transit' do
        subject(:status) { create(:physical_entry_status, :in_transit) }

        it 'returns the general unavailable value' do
          expect(status.send(value)).to eql I18n.t(value, scope: namespace)
        end
      end

      context 'with an Aeon location and an item on loan' do
        subject(:status) { create(:physical_entry_status, :checked_out, :aeon_onsite) }

        it 'keeps the appointment value' do
          expect(status.send(value)).to eql I18n.t([:appointment, value].join('.'), scope: namespace)
        end
      end

      context 'with an Archives location' do
        subject(:status) { create(:physical_entry_status, :unavailable, :unrequestable) }

        it 'keeps the in person only value' do
          expect(status.send(value)).to eql I18n.t([:unrequestable, value].join('.'), scope: namespace)
        end
      end

      context 'with an HSP location' do
        subject(:status) { create(:physical_entry_status, :unavailable, :hsp) }

        it 'keeps the appointment wording for the Historical Society' do
          expect(status.send(value)).to eql I18n.t([:hsp, value].join('.'), scope: namespace)
        end
      end

      context 'with the only item on reserve and out' do
        subject(:status) { create(:physical_entry_status, :checked_out, :reserve) }

        it 'returns the course reserve value' do
          expect(status.send(value)).to eql I18n.t([:reserve, value].join('.'), scope: namespace,
                                                                                library: status.location.library_name)
        end
      end

      context 'with an item on loan' do
        subject(:status) { create(:physical_entry_status, :checked_out) }

        it 'returns the checked out value' do
          expect(status.send(value)).to eql I18n.t([:checked_out, value].join('.'), scope: namespace)
        end
      end

      context 'with a missing item' do
        subject(:status) { create(:physical_entry_status, :missing) }

        it 'returns the missing value' do
          expect(status.send(value)).to eql I18n.t([:missing, value].join('.'), scope: namespace)
        end
      end

      context 'with a lost item' do
        subject(:status) { create(:physical_entry_status, :lost) }

        it 'returns the missing value' do
          expect(status.send(value)).to eql I18n.t([:missing, value].join('.'), scope: namespace)
        end
      end
    end
  end

  describe '#label' do
    include_examples 'returns expected translation values for', :label

    context 'when a non-standard status' do
      subject(:status) { create(:physical_entry_status, status: 'unknown') }

      it 'returns raw status' do
        expect(status.label).to eql 'Unknown'
      end
    end
  end

  describe '#description' do
    include_examples 'returns expected translation values for', :description

    context 'when checked out with a due date' do
      subject(:status) { create(:physical_entry_status, :checked_out, :due) }

      it 'includes the formatted due date' do
        expect(status.description)
          .to eql I18n.t('alma.availability.physical.unavailable.checked_out.description_due', date: '12/12/26')
      end
    end

    context 'when missing with a due date' do
      subject(:status) { create(:physical_entry_status, :missing, :due) }

      it 'does not mention the due date' do
        expect(status.description)
          .to eql I18n.t('alma.availability.physical.unavailable.missing.description')
      end
    end

    context 'when a non-standard status' do
      subject(:status) { create(:physical_entry_status, status: 'unknown') }

      it 'returns nil' do
        expect(status.description).to be_nil
      end
    end
  end

  describe '#reserve?' do
    it 'is true for the only item on reserve' do
      expect(create(:physical_entry_status, :reserve)).to be_reserve
    end

    it 'is false for a circulating item' do
      expect(create(:physical_entry_status)).not_to be_reserve
    end
  end

  describe '#in_person_only?' do
    it 'is true for the only item at reference' do
      expect(create(:physical_entry_status, :reference)).to be_in_person_only
    end

    it 'is true for the only item in place but not loanable' do
      expect(create(:physical_entry_status, :not_loanable)).to be_in_person_only
    end

    it 'is false for the only item unavailable and not loanable, since an ILL request can be made' do
      expect(create(:physical_entry_status, :unavailable, :not_loanable)).not_to be_in_person_only
    end

    it 'is false for a circulating item' do
      expect(create(:physical_entry_status)).not_to be_in_person_only
    end
  end
end
