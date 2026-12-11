# frozen_string_literal: true

module Catalog
  # Extends Blacklight v9.2.1 component to customize the template and clamp long titles.
  class ResultsTitleComponent < Blacklight::DocumentTitleComponent
    def initialize(title = nil, classes: 'index_title document-title-heading h5', **)
      super
    end

    # The counter and linked title inside the design system's expand text, so they wrap as one run of text and a
    # long title is clamped with a "More" toggle.
    # @return [ActiveSupport::SafeBuffer]
    def title
      content_tag('pennlibs-expand-text', safe_join([counter, super].compact, ' '))
    end
  end
end
