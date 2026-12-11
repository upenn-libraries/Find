# frozen_string_literal: true

FactoryBot.define do
  factory :physical_entry_status, class: 'Inventory::List::Entry::Physical::Status' do
    status { Inventory::Constants::AVAILABLE }
    location { create :location }

    # Attributes of the holding's first item. An Alma::BibItem is only built when one of them is set.
    transient do
      process_type { nil }
      due_date { nil }
      item_policy { nil }
      due_date_policy { nil }
    end

    item do
      item_data = {
        'process_type' => ({ 'value' => process_type } if process_type),
        'due_date' => due_date&.utc&.iso8601,
        'policy' => ({ 'value' => item_policy } if item_policy),
        'due_date_policy' => due_date_policy
      }.compact
      Alma::BibItem.new('item_data' => item_data) if item_data.any?
    end
    single_item { item_policy.present? || due_date_policy.present? }

    trait :check_holdings do
      status { Inventory::Constants::CHECK_HOLDINGS }
    end

    trait :unavailable do
      status { Inventory::Constants::UNAVAILABLE }
    end

    trait :aeon_onsite do
      location { create :location, :aeon_onsite }
    end

    trait :aeon_offsite do
      location { create :location, :aeon_offsite }
    end

    trait :offsite do
      location { create :location, :libra }
    end

    trait :unrequestable do
      location { create :location, :archives }
    end

    trait :hsp do
      location { create :location, :hsp }
    end

    trait :reserve do
      item_policy { Settings.fulfillment.policies.reserve }
    end

    trait :reference do
      item_policy { Settings.fulfillment.policies.reference }
    end

    trait :non_circ do
      item_policy { Settings.fulfillment.policies.non_circ }
    end

    trait :not_loanable do
      due_date_policy { Settings.fulfillment.due_date_policy.not_loanable }
    end

    trait :checked_out do
      status { Inventory::Constants::UNAVAILABLE }
      process_type { 'LOAN' }
    end

    trait :due do
      due_date { Time.zone.parse('2026-12-12T17:00:00Z') }
    end

    trait :missing do
      status { Inventory::Constants::UNAVAILABLE }
      process_type { 'MISSING' }
    end

    trait :lost do
      status { Inventory::Constants::UNAVAILABLE }
      process_type { 'LOST_LOAN' }
    end

    trait :in_transit do
      status { Inventory::Constants::UNAVAILABLE }
      process_type { 'TRANSIT' }
    end

    skip_create
    initialize_with { new(**attributes) }
  end
end
