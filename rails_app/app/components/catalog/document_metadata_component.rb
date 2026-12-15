# frozen_string_literal: true

module Catalog
  # Override DocumentMetadataComponent from Blacklight 9.2.1 to render our custom MetadataFieldLayoutComponent.
  # The default classes leave out the Bootstrap row.
  class DocumentMetadataComponent < Blacklight::DocumentMetadataComponent
    def initialize(fields: [], classes: %w[document-metadata dl-invert], **)
      super

      @field_layout = Catalog::MetadataFieldLayoutComponent
    end
  end
end
