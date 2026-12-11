# frozen_string_literal: true

module Account
  # Controller for submitting new Alma/ILL requests and displaying the "shelf" (containing Alma requests &
  # Illiad transactions & Alma loans).
  class RequestsController < AccountController
    # The record action fills a Turbo frame, which can't follow a redirect to the login page; it renders empty instead.
    before_action :authenticate_user!, except: :record
    before_action :block_ineligible_users, only: :ill

    rescue_from Shelf::Service::AlmaRequestError, Shelf::Service::IlliadRequestError do |e|
      Honeybadger.notify(e)
      Rails.logger.error(e.message)
      redirect_back_or_to requests_path, alert: 'There was an unexpected issue with your request.'
    end

    # Action for initializing an ILL form.
    # GET /account/requests/ill/new
    def ill
      @request = Fulfillment::Service.request(requester: current_user, endpoint: :illiad, **raw_params)

      if @request.proxied? && !current_user.proxy_submit_eligible?
        flash.now[:alert] = t('fulfillment.validation.no_proxy_requests')
      elsif @request.proxied? && !@request.patron.alma_record?
        flash.now[:alert] = t('fulfillment.validation.proxy_invalid')
      end
    end

    # Submission logic using form params and request broker service
    # POST /account/request/submit
    def create
      outcome = Fulfillment::Service.submit(requester: current_user, **raw_params)
      if outcome.success?
        key, words = outcome.notice
        flash[:notice] = t("fulfillment.outcome.flash.#{key}", **words)
        contextual_outcome_redirect(outcome)
      else
        flash[:alert] = t('fulfillment.outcome.flash.failed', errors: outcome.error_message)
        redirect_back_or_to root_path
      end
    end

    # List all shelf entries. Supports sort & filter params.
    # GET /account/requests and GET /account/shelf
    def index
      @listing = shelf_service.find_all(**filtering_and_sorting_params)
    end

    # Entries on the shelf for one catalog record, loaded into a frame on the record page.
    # GET /account/requests/record/:mms_id
    def record
      mms_id = params[:mms_id]
      entries = current_user ? shelf_service.find_all.select { |entry| entry.mms_id == mms_id } : []
      render Account::ShelfRecordComponent.new(entries: entries, mms_id: mms_id), layout: false
    rescue StandardError => e
      # An error page in the frame would break the record page, so the frame comes back empty.
      Honeybadger.notify(e)
      render Account::ShelfRecordComponent.new(entries: [], mms_id: mms_id), layout: false
    end

    # GET /account/requests/:system/:type/:id
    def show
      @entry = shelf_service.find(params[:system], params[:type], params[:id])
    end

    # Renew an Alma loan. Alma's renewal response gives no reason for a refusal, so the failure message names the
    # next step only.
    # POST /account/requests/ils/loan/:id/renew
    def renew
      response = shelf_service.renew_loan(params[:id])

      if response.renewed?
        flash[:notice] = t('account.shelf.renew.success', date: renewal_due_date(response))
      else
        flash[:alert] = t('account.shelf.renew.failure')
      end

      redirect_to request_path(:ils, :loan, params[:id])
    end

    # Renew all eligible Alma loans. Displaying the messages returned by the Alma gem.
    # POST /account/requests/ils/loan/renew_all
    def renew_all
      responses = shelf_service.renew_all_loans

      # @note when a large group of loans is renewed, the length of the alert content can lead to a cookie
      #       overflow. Existing cookies make precisely determining when it is OK to add a lot of flash content very
      #       difficult. If/when we change our session storage backend, we can return the detailed renewal info to the
      #       flash.
      flash_type, alert_text = if responses.all?(&:renewed?)
                                 [:notice, t('account.shelf.renew_all.mass_renewal')]
                               else
                                 [:alert, t('account.shelf.renew_all.mass_renewal_with_issues')]
                               end
      flash[flash_type] = alert_text

      redirect_to requests_path
    end

    # Cancel an Alma HOLD request.
    # DELETE /account/requests/ils/hold/:id
    def delete_hold
      shelf_service.cancel_hold(params[:id])

      redirect_to requests_path, notice: t('account.shelf.cancel.success')
    end

    # Moves completed scan requests to "Request Finished" status - doesn't really delete.
    # DELETE /account/requests/ill/transaction/:id
    def delete_transaction
      shelf_service.delete_scan_transaction(params[:id])

      redirect_to requests_path, notice: t('account.shelf.delete.success')
    end

    private

    def shelf_service
      @shelf_service ||= Shelf::Service.new(current_user.uid)
    end

    # The new due date in the Shelf's date format, or Alma's raw value if it can't be parsed.
    # @param response [Alma::RenewalResponse]
    # @return [String]
    def renewal_due_date(response)
      Time.zone.parse(response.due_date).strftime('%m/%d/%y')
    rescue ArgumentError, TypeError
      response.due_date
    end

    # Redirect to the shelf only for request types that create an entry on the shelf
    # @param outcome [Fulfillment::Service::Outcome]
    def contextual_outcome_redirect(outcome)
      case outcome.delivery
      when Fulfillment::Options::Deliverable::DOCDEL
        redirect_back_or_to root_path
      else
        redirect_to shelf_path
      end
    end

    def raw_params
      params.except(:controller, :action).to_unsafe_h.deep_symbolize_keys
    end

    def filtering_and_sorting_params
      sort_parts = params[:sort]&.rpartition('_')

      {
        filters: params[:filters]&.map(&:to_sym),
        sort: sort_parts&.first&.to_sym,
        order: sort_parts&.last&.to_sym
      }.compact_blank
    end

    def block_ineligible_users
      block_message = if current_user.ill_restricted_user_group?
                        t('account.ill.restricted_user_html', ill_guide_url: I18n.t('urls.guides.ill'))
                      elsif current_user.ill_blocked?
                        t('account.ill.blocked_html', ill_guide_url: I18n.t('urls.guides.ill'))
                      end

      redirect_to root_path, alert: block_message if block_message.present?
    end
  end
end
