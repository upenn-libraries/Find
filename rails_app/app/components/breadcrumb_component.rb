# frozen_string_literal: true

# One crumb in the breadcrumb trail. A crumb without an href is the current page: it links to itself and is marked
# with aria-current.
class BreadcrumbComponent < ViewComponent::Base
  # @param href [String, nil] leave out for the current page
  # @param after [ActiveSupport::SafeBuffer, nil] content shown after the link, such as the service switcher
  # @param options [Hash] attributes for the list item
  def initialize(href: nil, after: nil, **options)
    @href = href.presence
    @after = after
    @options = options

    @options[:class] = Array.wrap(@options[:class]).append('pl-crumb')
  end

  def call
    tag.li(**@options) do
      safe_join([tag.a(href: @href || helpers.request.fullpath, 'aria-current': ('page' unless @href)) { content },
                 @after].compact)
    end
  end
end
