# frozen_string_literal: true

# Inline SVG icons from the Untitled UI line set (https://www.untitledui.com/icons), drawn in the current text color,
# sized by the design system's pl-icon and hidden from assistive technology. To add an icon, save its SVG to
# app/assets/images/icons/<name>.svg.
module IconHelper
  ICON_DIR = Rails.root.join('app/assets/images/icons')

  # @param name [Symbol, String] the file name without .svg
  # @param css_class [String, nil]
  # @param slot [String, nil] the slot of a design system component the icon goes in
  # @return [ActiveSupport::SafeBuffer]
  def untitled_icon(name, css_class: nil, slot: nil)
    attributes = tag.attributes(class: ['pl-icon', css_class], width: '1em', height: '1em', focusable: 'false',
                                slot: slot, aria: { hidden: true })
    IconHelper.source(name).sub('<svg', "<svg #{attributes}").html_safe # rubocop:disable Rails/OutputSafety
  end

  # @param name [Symbol, String]
  # @return [String] the icon file's markup
  # @raise [ArgumentError] when there is no such icon
  def self.source(name)
    path = ICON_DIR.join("#{name}.svg")
    raise ArgumentError, "No icon named #{name} in #{ICON_DIR}" unless path.file?

    path.read
  end
end
