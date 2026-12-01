# frozen_string_literal: true

# Speed: load the two small icon sheets (Academicons, Scholar Icons) without blocking the
# first paint. Font Awesome stays a normal stylesheet because most visible icons use it.
# Wraps the theme's {% al_icons_styles %} tag (al_icons gem); nothing else changes.
require "al_icons"

module AlIcons
  class IconStylesTag
    NON_BLOCKING = /<!-- (Academicons|Scholar Icons) -->\s*<link defer rel="stylesheet" ([^>]*)>/.freeze

    alias_method :render_blocking, :render

    def render(context)
      render_blocking(context).gsub(NON_BLOCKING) do
        attrs = Regexp.last_match(2)
        %(<!-- #{Regexp.last_match(1)} (non-blocking) -->\n) +
          %(<link rel="stylesheet" media="print" onload="this.media='all'" #{attrs}>\n) +
          %(<noscript><link rel="stylesheet" #{attrs}></noscript>)
      end
    end
  end
end
