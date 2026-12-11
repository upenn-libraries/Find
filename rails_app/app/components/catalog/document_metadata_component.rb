# frozen_string_literal: true

module Catalog
  # Override DocumentMetadataComponent from Blacklight v9.2.1 to render our custom MetadataFieldLayoutComponent, and to
  # remove the Bootstrap row from its default classes.
  class DocumentMetadataComponent < Blacklight::DocumentMetadataComponent
    def initialize(fields: [], classes: %w[document-metadata dl-invert], **)
      super

      @field_layout = Catalog::MetadataFieldLayoutComponent
    end
  end
end
