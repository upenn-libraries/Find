# frozen_string_literal: true

describe Fulfillment::Outcome do
  let(:outcome) { described_class.new(**params) }
  let(:request) { build(:fulfillment_request, :with_item, :pickup) }

  context 'with errors present' do
    let(:params) { { errors: ['Error message'], request: request } }

    it 'has errors' do
      expect(outcome.errors).to eq params[:errors]
    end

    it 'has a failed state' do
      expect(outcome).to be_failed
    end
  end

  context 'with no errors' do
    let(:params) { { request: request, confirmation_number: '54321' } }

    it 'has a success state' do
      expect(outcome).to be_success
    end

    it 'has a confirmation number' do
      expect(outcome.confirmation_number).to eq params[:confirmation_number]
    end

    it 'has the proper item_desc' do
      expect(outcome.item_desc).to eq("#{request.params.title} - #{request.params.author}")
    end

    it 'has the proper fulfillment_desc' do
      pickup_location = outcome.send(:human_readable_pickup_location)
      expect(pickup_location).to be_present
      expect(outcome.fulfillment_desc).to eq(
        I18n.t('fulfillment.outcome.email.pickup', pickup_location: outcome.send(:human_readable_pickup_location),
                                                   turnaround: I18n.t('turnaround.pickup'),
                                                   hold_shelf: I18n.t('turnaround.hold_shelf'))
      )
    end
  end

  context 'with a pickup request having a pickup location with no mapped pickup location name' do
    let(:params) do
      { request: build(:fulfillment_request, :with_item, :ill_pickup, pickup_location: pickup_location),
        confirmation_number: '87654' }
    end
    let(:pickup_location) { 'myNewLocation' }

    it 'has the proper fulfillment_desc' do
      expect(outcome.fulfillment_desc).to eq(
        I18n.t('fulfillment.outcome.email.pickup', pickup_location: pickup_location,
                                                   turnaround: I18n.t('turnaround.partner_loan'),
                                                   hold_shelf: I18n.t('turnaround.hold_shelf'))
      )
    end
  end

  describe '#notice' do
    let(:params) { { request: request, confirmation_number: '54321' } }

    context 'with a pickup request' do
      it 'returns the hold key with the email and pickup location' do
        expect(outcome.notice).to eq [:hold, { email: request.patron.email,
                                               location: outcome.send(:human_readable_pickup_location) }]
      end
    end

    context 'with a mail request' do
      let(:request) { build(:fulfillment_request, :with_item, :books_by_mail) }

      it 'returns the delivery key' do
        expect(outcome.notice).to eq [:hold_delivery, {}]
      end
    end

    context 'with a scan request' do
      let(:request) { build(:fulfillment_request, :with_item, :scan_deliver) }

      it 'returns the scan key with its turnaround' do
        expect(outcome.notice).to eq [:scan, { turnaround: I18n.t('turnaround.scan') }]
      end
    end

    context 'with a docdel request' do
      let(:request) { build(:fulfillment_request, :with_item, :docdel) }

      it 'returns the docdel key' do
        expect(outcome.notice).to eq [:docdel, {}]
      end
    end
  end

  describe '#kind' do
    let(:params) { { request: request, confirmation_number: '54321' } }

    it 'returns :hold for a pickup request' do
      expect(outcome.kind).to eq :hold
    end

    context 'with a scan request' do
      let(:request) { build(:fulfillment_request, :with_item, :scan_deliver) }

      it 'returns :scan' do
        expect(outcome.kind).to eq :scan
      end
    end

    context 'with a docdel request' do
      let(:request) { build(:fulfillment_request, :with_item, :docdel) }

      it 'returns :scan' do
        expect(outcome.kind).to eq :scan
      end
    end
  end

  context 'with an ILL_PICKUP request' do
    let(:params) do
      { request: build(:fulfillment_request, :with_item, :ill_pickup, pickup_location: 'Van Pelt Library'),
        confirmation_number: '87654' }
    end

    it 'has the proper fulfillment_desc' do
      pickup_location = outcome.send(:human_readable_pickup_location)
      expect(pickup_location).to be_present
      expect(outcome.fulfillment_desc).to eq(
        I18n.t('fulfillment.outcome.email.pickup', pickup_location: pickup_location,
                                                   turnaround: I18n.t('turnaround.partner_loan'),
                                                   hold_shelf: I18n.t('turnaround.hold_shelf'))
      )
    end
  end

  context 'with a mail request' do
    let(:params) { { request: build(:fulfillment_request, :with_item, :books_by_mail), confirmation_number: '1' } }

    it 'includes the mail turnaround' do
      expect(outcome.fulfillment_desc).to include I18n.t('turnaround.mail')
    end
  end
end
