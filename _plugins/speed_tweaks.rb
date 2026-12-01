# frozen_string_literal: true

# Small page-speed tweaks applied to the finished HTML of every page (OUR addition).
#  1. Code-highlighting stylesheets never block the first paint. Pages without highlighted code
#     don't download them at all: the <link> elements stay (theme.js looks them up by id) but
#     get no href.
#  2. The home-page profile photo is fetched first (fetchpriority="high"), since it is on the
#     first screen.
module SpeedTweaks
  HIGHLIGHT_LINK = /<link([^>]*?)\shref="([^"]*jekyll-pygments-themes-[^"]*)"([^>]*id="highlight_theme_(?:light|dark)"[^>]*)>/.freeze

  def self.apply(doc)
    html = doc.output
    return unless html.is_a?(String) && html.include?("</html>")

    if html.include?('class="highlight')
      # code present (e.g. the hidden BibTeX boxes): still load it, but without blocking the first
      # paint. theme.js switches the media to "" (light) or "none" (dark) once the theme is applied.
      html = html.sub('media="" id="highlight_theme_light"', 'media="print" id="highlight_theme_light"')
    else
      html = html.gsub(HIGHLIGHT_LINK) { %(<link#{Regexp.last_match(1)} data-href="#{Regexp.last_match(2)}"#{Regexp.last_match(3)}>) }
    end
    html = html.sub(/<img([^>]*class="hero-img"[^>]*)loading="eager"/) do
      %(<img#{Regexp.last_match(1)}loading="eager" fetchpriority="high")
    end
    doc.output = html
  end
end

Jekyll::Hooks.register [:pages, :documents], :post_render do |doc|
  SpeedTweaks.apply(doc) if doc.output_ext == ".html"
end
