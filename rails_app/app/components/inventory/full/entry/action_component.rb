# frozen_string_literal: true

module Inventory
  module Full
    module Entry
      # The action for an entry: request it, log in to request it, or view it online.
      class ActionComponent < ViewComponent::Base
        attr_reader :entry, :user

        # @param entry [Inventory::Entry]
        # @param user [User, nil] user is necessary to show `Log in to request item`
        def initialize(entry:, user: nil)
          @entry = entry
          @user = user
        end

        # The Archives don't lend or deliver, and a copy on course reserve is borrowed at the desk.
        # @return [Boolean]
        def render?
          !(entry.physical? && (location_policy.archives? || entry.reserve?))
        end

        # @return [Inventory::LocationPolicy]
        def location_policy
          entry.location.policy
        end

        # Return true if request options are only available after login
        # @return [Boolean]
        def require_authentication_for_requesting?
          !user && location_policy.requires_authentication?
        end

        # @return [Boolean]
        def physical_unavailable?
          entry.status == Inventory::Constants::UNAVAILABLE
        end

        # @return [Boolean]
        def electronic_unavailable?
          entry.status == Inventory::Constants::ELEC_UNAVAILABLE
        end

        # @return [Hash] parameters for the fulfillment form
        def fulfillment_form_params
          {
            mms_id: entry.mms_id,
            holding_id: entry.id,
            host_record_id: entry.host_record_id,
            location_code: entry.location.code
          }
        end

        # @return [String]
        def button_classes
          'pl-button pl-button--success'
        end

        # Link to the Historical Society of Pennsylvania's own appointment site.
        # @return [ActiveSupport::SafeBuffer]
        def hsp_link
          link_to t('urls.requesting_info.hsp_appointment'), class: button_classes, target: '_blank', rel: 'noopener' do
            icon = helpers.untitled_icon(:link_external, css_class: 'fi-icon--leaving')
            safe_join([t('requests.form.buttons.hsp'), icon], ' ')
          end
        end
      end
    end
  end
end
