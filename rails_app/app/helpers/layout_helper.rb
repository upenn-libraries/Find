# frozen_string_literal: true

# Local overrides for Blacklight layout helpers
module LayoutHelper
  include Blacklight::LayoutHelperBehavior

  # Overriding method from Blacklight v9.2.1 to remove the Bootstrap column class
  # @return [String (frozen)]
  def show_content_classes
    'show-document'
  end

  # Set content for the page title which is read and displayed by Blacklight's base layout
  # @param title [String] the title of the page
  # @param document_title [String, nil] the title of the document
  # @return [String (frozen)]
  def page_title(title, document_title: nil)
    content_for(:page_title) { [title, document_title, application_name].compact.join(' · ') }
  end

  # Set the page's heading and lede, which the base layout displays in the band under the breadcrumb
  # @param heading [String]
  # @param lede [String, nil]
  # @return [nil]
  def page_intro(heading, lede = nil)
    content_for(:page_intro) do
      safe_join([tag.h1(heading),
                 (tag.p(lede, class: 'pl-line-length pl-font-size-l pl-margin-b-0') if lede)].compact)
    end
  end

  # Overriding method from Blacklight v9.2.1 to use the design system's viewport margins, and to add a class to the
  # home page (catalog#index without search params) and to a search with no results
  # @return [String]
  def container_classes
    return 'fi-home' if catalog_index_page? && !has_search_parameters?
    return 'pl-viewport-margins fi-no-results' if catalog_index_page? && no_results?

    'pl-viewport-margins'
  end

  # @return [Boolean]
  def catalog_index_page?
    controller_name == 'catalog' && action_name == 'index'
  end

  # @return [Boolean] whether a search ran and matched nothing
  def no_results?
    has_search_parameters? && !show_sort_and_per_page?
  end
end
