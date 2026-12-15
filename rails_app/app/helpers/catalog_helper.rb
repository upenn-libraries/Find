# frozen_string_literal: true

# Helper for Catalog-related functionality
module CatalogHelper
  include Blacklight::CatalogHelperBehavior

  # @param document [SolrDocument]
  # @return [ActiveSupport::SafeBuffer]
  def as_badge(document)
    tag.span(document[:value].first, class: %w[badge bg-secondary])
  end

  # A MARC tag for the MARC view, linked to its Library of Congress definition when it is a standard MARC 21 field
  # @param code [String]
  # @return [ActiveSupport::SafeBuffer]
  def marc_tag(code)
    name = t("marc.fields.#{code}", default: nil)
    return tag.span(code, class: 'fi-marc__tag') unless name

    link_to code, t('urls.marc.field', tag: code), class: 'fi-marc__tag', target: '_blank', rel: 'noopener',
                                                   title: name, aria: { label: "#{code}, #{name}" }
  end

  # Index field helper_method: clamps a field's values to two lines with the design system's expand text. The label
  # is repeated inside the clamp so a long value wraps under it; bl-document.css visually hides the field's dt.
  # @param options [Hash] Blacklight's field rendering options (:value, :config)
  # @return [ActiveSupport::SafeBuffer]
  def expand_text(options)
    label = tag.span(t('blacklight.search.index.label', label: options[:config].display_label(:index)),
                     class: 'fi-expand-text__label', aria: { hidden: true })
    content_tag('pennlibs-expand-text', safe_join([label, safe_join(Array.wrap(options[:value]), ', ')], ' '), lines: 2)
  end

  # Results from other sources for the current search, shown in the search aside beside the catalog results.
  # @return [AdditionalResults::AdditionalResultsComponent]
  def search_aside_results
    AdditionalResults::AdditionalResultsComponent.new(params: params, sources: %w[summon])
  end

  # @return [Boolean] whether the search aside has anything to show for the current search
  def search_aside?
    search_aside_results.render?
  end

  # The state of the search aside, from a cookie shared by all library.upenn.edu sites and set by
  # aside_toggle_controller.js: {"expanded":true,"details":{"articles-plus":false}}. Anything missing is expanded.
  # @return [Hash]
  def search_aside_state
    @search_aside_state ||= begin
      state = JSON.parse(cookies['pennlibs-search-aside'].to_s)
      state.is_a?(Hash) ? state : {}
    rescue JSON::ParserError
      {}
    end
  end

  # @return [Boolean] whether the reader has hidden the search aside (it can be hidden on wide screens)
  def search_aside_hidden?
    search_aside_state['expanded'] == false
  end

  # @param id [String] the section's data-search-aside-id
  # @return [Boolean] whether a section of the search aside is expanded
  def search_aside_detail_expanded?(id)
    details = search_aside_state['details']
    !(details.is_a?(Hash) && details[id] == false)
  end

  # How many copies a physical holding has, in the reader's words: "1 copy", "3 copies", or when some are out,
  # "2 of 3 copies available". Nothing for a holding with a coverage statement, whose items are parts of a run rather
  # than copies.
  # @param entry [Inventory::List::Entry::Physical]
  # @return [String, nil]
  def copies_label(entry)
    return unless entry.physical? && entry.count.present? && entry.coverage_statement.blank?

    total = entry.count.to_i
    available = entry.available_count
    return t('inventory.copies', count: total) if total <= 1 || available >= total

    t('inventory.copies_available', available: available, count: total)
  end
end
