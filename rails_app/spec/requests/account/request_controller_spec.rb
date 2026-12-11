# frozen_string_literal: true

describe 'Account Requests requests' do
  include Alma::ApiMocks::User

  describe 'when not authenticated' do
    it 'redirects shelf reads to login' do
      get shelf_path
      expect(response).to redirect_to new_user_session_path
    end

    it 'redirects request submissions to login' do
      post requests_path
      expect(response).to redirect_to new_user_session_path
    end
  end

  # GET /account/requests/ill/new
  context 'when viewing ILL form' do
    context 'when user is not in an eligible user group to make ILL requests' do
      let(:user) { create(:user, :courtesy_borrower) }

      before do
        login_as user
        get ill_new_request_path
      end

      it 'redirects to root_path' do
        expect(response).to redirect_to root_url
      end

      it 'displays alert with relevant message' do
        follow_redirect!
        expect(response.body).to include I18n.t('account.ill.restricted_user_html',
                                                ill_guide_url: I18n.t('urls.guides.ill')).html_safe
      end
    end

    context 'when user has an Illiad block and therefore cannot make ILL requests' do
      let(:user) { create(:user) }

      before do
        allow(user).to receive(:ill_blocked?).and_return(true)
        login_as user
        get ill_new_request_path
      end

      it 'displays alert with relevant message' do
        follow_redirect!
        expect(response.body).to include I18n.t('account.ill.blocked_html',
                                                ill_guide_url: I18n.t('urls.guides.ill')).html_safe
      end
    end

    context 'with a successful request submission' do
      let(:user) { create :user }
      let(:mock_outcome) do
        instance_double Fulfillment::Outcome, success?: true, delivery: delivery_method, notice: notice
      end
      let(:notice) { [:hold, { email: user.email, location: 'Van Pelt Library' }] }

      before do
        allow(Fulfillment::Service).to receive(:submit).and_return(mock_outcome)
        login_as user
        post requests_path
      end

      context 'with DocDel delivery' do
        let(:delivery_method) { Fulfillment::Options::Deliverable::DOCDEL }
        let(:notice) { [:docdel, {}] }

        it 'redirects back or to the root path' do
          expect(response).to redirect_to root_url
        end
      end

      context 'with delivery method that creates an entry in the shelf' do
        let(:delivery_method) { Fulfillment::Options::Deliverable::PICKUP }

        it 'redirects to the shelf' do
          expect(response).to redirect_to shelf_path
        end

        it 'says where and which address we will email' do
          expect(flash[:notice]).to eq I18n.t('fulfillment.outcome.flash.hold',
                                              email: user.email, location: 'Van Pelt Library')
        end
      end

      context 'with mail delivery' do
        let(:delivery_method) { Fulfillment::Options::Deliverable::MAIL }
        let(:notice) { [:hold_delivery, {}] }

        it 'says it is on its way' do
          expect(flash[:notice]).to eq I18n.t('fulfillment.outcome.flash.hold_delivery')
        end
      end
    end

    context 'with a failed request submission' do
      let(:user) { create :user }
      let(:mock_outcome) { instance_double Fulfillment::Outcome, success?: false, error_message: 'no item' }

      before do
        allow(Fulfillment::Service).to receive(:submit).and_return(mock_outcome)
        login_as user
        post requests_path
      end

      it 'says nothing was placed' do
        expect(flash[:alert]).to eq I18n.t('fulfillment.outcome.flash.failed', errors: 'no item')
      end
    end
  end

  # PATCH /account/requests/ils/loan/:id/renew
  context 'when renewing a loan' do
    let(:user) { create :user }
    let(:loan_id) { '123456' }

    before { login_as user }

    context 'when Alma renews it' do
      before do
        stub_alma_user_renew_loan_success(user_id: user.uid, loan_id: loan_id,
                                          response_body: { 'loan_id' => loan_id, 'title' => 'A book',
                                                           'due_date' => '2026-12-01T17:00:00Z' })
        patch ils_renew_request_path(loan_id)
      end

      it 'says what it is now due' do
        expect(flash[:notice]).to eq I18n.t('account.shelf.renew.success', date: '12/01/26')
      end
    end

    context 'when Alma refuses' do
      before do
        stub_alma_user_renew_loan_failure(user_id: user.uid, loan_id: loan_id)
        patch ils_renew_request_path(loan_id)
      end

      it 'says what to do instead' do
        expect(flash[:alert]).to eq I18n.t('account.shelf.renew.failure')
      end
    end
  end
end
