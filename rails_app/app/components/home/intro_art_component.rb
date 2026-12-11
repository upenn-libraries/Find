# frozen_string_literal: true

module Home
  # Art for the home page's hero (https://designsystem.library.upenn.edu/patterns/hero/): a IIIF image with a wide crop
  # and a portrait crop for narrow screens, and a caption citing its source. The art is configured under
  # `home_intro_art` in config/settings.yml, with its alt text and caption under `home.intro_art.<name>` in the locales.
  class IntroArtComponent < Blacklight::Component
    SIZES = '100vw'

    # Below this width the hero uses the portrait crop
    NARROW_MEDIA = '(max-width: 48em)'

    NARROW_WIDTHS = [400, 800].freeze
    WIDTHS = [1200, 1800, 2400].freeze

    attr_reader :name, :art

    # @param name [String] the option's name, which also keys its alt text and caption in the locales
    # @param art [Config::Options, nil] the crops and source for that option
    def initialize(name:, art:)
      @name = name
      @art = art
    end

    def render?
      art.present?
    end

    def call
      helpers.content_for(:head, preloads)
      tag.figure { safe_join([picture, caption]) }
    end

    private

    # @return [String]
    def picture
      picture_tag(hero: 'art-direction') do
        safe_join([tag.source(srcset: srcset(art.narrow_region, NARROW_WIDTHS), media: NARROW_MEDIA, sizes: SIZES),
                   default_image])
      end
    end

    # The wide crop
    # @return [String]
    def default_image
      region = art.region
      image_tag iiif_url(region, WIDTHS.first),
                srcset: srcset(region, WIDTHS), sizes: SIZES, alt: t("#{scope}.alt"),
                fetchpriority: 'high'
    end

    # Preload each crop for the screens that use it
    # @return [ActiveSupport::SafeBuffer]
    def preloads
      safe_join([preload(art.narrow_region, NARROW_WIDTHS, NARROW_MEDIA),
                 preload(art.region, WIDTHS, "not all and #{NARROW_MEDIA}")])
    end

    # @return [ActiveSupport::SafeBuffer]
    def preload(region, widths, media)
      tag.link(rel: 'preload', as: 'image', fetchpriority: 'high', imagesrcset: srcset(region, widths),
               imagesizes: SIZES, media: media)
    end

    # A credit line: yearbook art cites its volume, year and the yearbooks collection; other art has a linked caption
    # @return [ActiveSupport::SafeBuffer]
    def caption
      tag.figcaption { safe_join(yearbook? ? yearbook_citation : [link_to(t("#{scope}.caption"), art.source_url)]) }
    end

    # @return [Array<String>] an optional credit, the volume linked to its source, its year and the collection
    def yearbook_citation
      collection = link_to(t('home.intro_art.yearbooks'), Settings.home_intro_art.yearbooks_url)
      [credit, link_to(t("#{scope}.volume"), art.source_url), ', ',
       t('home.intro_art.yearbooks_html', collection: collection, year: t("#{scope}.imprint"))].compact
    end

    # @return [String, nil] the maker or title, for art that has one
    def credit
      "#{t("#{scope}.credit")} " if I18n.exists?("#{scope}.credit")
    end

    # @return [Boolean]
    def yearbook?
      art.yearbook.present? && Settings.home_intro_art.yearbooks_url.present?
    end

    # @return [String] the locale scope for this art
    def scope
      "home.intro_art.#{name}"
    end

    # @param region [String] an IIIF region, such as a percentage crop
    # @param widths [Array<Integer>]
    # @return [String] urls formatted for a srcset attribute
    def srcset(region, widths)
      widths.map { |width| "#{iiif_url(region, width)} #{width}w" }.join(', ')
    end

    # IIIF Image API 3: {base}/{id}/{region}/{size}/{rotation}/{quality}.{format}
    # @return [String]
    def iiif_url(region, width)
      "#{Settings.iiif_image_base_url}/#{art.uuid}/#{region}/#{width},/0/default.jpg"
    end
  end
end
