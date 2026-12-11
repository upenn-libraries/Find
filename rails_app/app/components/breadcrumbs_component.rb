# frozen_string_literal: true

# The design system's breadcrumb, rendered by the base layout. Every trail opens with the Penn Libraries site and
# this application (with the service switcher), followed by the page's own crumbs.
class BreadcrumbsComponent < ViewComponent::Base
  renders_many :breadcrumbs, BreadcrumbComponent

  # @param options [Hash] attributes for the nav, such as a class
  def initialize(**options)
    @options = options
  end

  def call
    tag.nav('aria-label': t('breadcrumbs.aria'), **@options) do
      tag.div(trail, class: 'pl-viewport-margins')
    end
  end

  private

  # @return [ActiveSupport::SafeBuffer]
  def trail
    tag.ol(class: 'pl-breadcrumb') { safe_join([home_breadcrumb, root_breadcrumb, *breadcrumbs]) }
  end

  # @return [String]
  def home_breadcrumb
    render(BreadcrumbComponent.new(href: t('urls.home'))) { t('breadcrumbs.home') }
  end

  # The current page when no crumbs follow it
  # @return [String]
  def root_breadcrumb
    render(BreadcrumbComponent.new(href: (helpers.root_path if breadcrumbs?), after: service_switcher)) do
      t('breadcrumbs.root')
    end
  end

  # Permanent across Turbo visits, otherwise the switcher renders twice when Turbo restores a cached page
  # @return [ActiveSupport::SafeBuffer]
  def service_switcher
    content_tag(:'pennlibs-service-switcher', nil, current: t('breadcrumbs.root'), id: 'service-switcher',
                                                   data: { turbo_permanent: true })
  end
end
