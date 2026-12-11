# frozen_string_literal: true

# Collects a page's breadcrumbs for the base layout, which renders the trail once. BreadcrumbsComponent supplies the
# opening crumbs, so a page adds only its own:
#
#   <% breadcrumb t('account.breadcrumbs.base'), href: account_path %>
#   <% breadcrumb t('account.fines_and_fees.page_heading') %>
module BreadcrumbsHelper
  # Add a crumb to the end of the trail
  # @param label [String]
  # @param href [String, nil] leave out for the current page
  # @return [Array<Hash>]
  def breadcrumb(label, href: nil)
    page_breadcrumbs << { label: label, href: href }
  end

  # @return [Array<Hash>]
  def page_breadcrumbs
    @page_breadcrumbs ||= []
  end
end
