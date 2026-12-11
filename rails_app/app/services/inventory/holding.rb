# frozen_string_literal: true

module Inventory
  # Make additional Holding info available that is only available by requesting a specific holding from the Alma API
  class Holding
    # MARC textual holdings statement fields: basic bibliographic unit, supplements and indexes
    STATEMENT_TAGS = { '866' => :volumes, '867' => :supplements, '868' => :indexes }.freeze

    attr_reader :bib_holding

    # delegate to alma bib holding
    delegate_missing_to :@bib_holding

    # Get a single Holding for a given mms_id, holding_id
    # @param mms_id [String] the Alma mms_id
    # @param holding_id [String] the Alma holding_id
    # @return [Inventory::Holding]
    def self.find(mms_id:, holding_id:)
      raise ArgumentError, 'Insufficient identifiers set' unless mms_id && holding_id

      holding = Alma::BibHolding.find(mms_id: mms_id, holding_id: holding_id)
      new(holding)
    end

    # @param [Alma::BibHolding] bib_holding
    def initialize(bib_holding)
      @bib_holding = bib_holding
    end

    # @return [String]
    def id
      bib_holding['holding_id']
    end

    # Holdings statements with their public notes, in record order. Fields with neither are skipped.
    # @return [Array<Hash>] each with :kind, :text (subfield a) and :note (subfield z, or nil)
    def statements
      return [] if marc.blank?

      marc.fields(STATEMENT_TAGS.keys).filter_map do |field|
        text, note = subfield_values(field.subfields).values_at('a', 'z')
        next unless text || note

        { kind: STATEMENT_TAGS[field.tag], text: text.to_s, note: note }
      end
    end

    # Returns the "public note" values from MARC 852 subfield z
    # @return [Array, nil]
    def notes
      return if marc.blank?

      marc&.fields('852')&.map do |field|
        field.filter_map { |sf|
          sf.value&.strip if sf.code == 'z'
        }.join(' ')
      end
    end

    # @return [MARC::Record, nil]
    def marc
      @marc ||= MARC::XMLReader.new(StringIO.new(@bib_holding['anies'].first)).first
    end

    private

    # @param subfields [Array<MARC::Subfield>]
    # @return [Hash{String => String, nil}] the joined values of each subfield code, nil when blank
    def subfield_values(subfields)
      subfields.group_by(&:code).transform_values { |group| group.filter_map(&:value).map(&:strip).join(' ').presence }
    end
  end
end
