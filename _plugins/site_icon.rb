# frozen_string_literal: true

# Site icon from assets/logos/
# ----------------------------
# In _config.yml set only:
#
#   site_icon: neuron-smooth.svg     # any SVG/PNG in assets/logos/
#
# and this plugin sets both theme options for you:
#   icon             -> the tab icon (the file itself, served from assets/logos/)
#   apple_touch_icon -> a 180×180 PNG for phone home screens:
#       1. uses  <name>-180.png  next to the logo if it exists (best for SVGs: export it from your design tool);
#       2. otherwise, for a PNG/JPG logo, makes  <name>-180.png  automatically with ImageMagick;
#       3. otherwise (SVG without a 180 PNG) warns and falls back to no home-screen icon.
#   (ImageMagick's built-in SVG renderer mangles gradients, so SVGs are never auto-rasterized.)
require "fileutils"

Jekyll::Hooks.register :site, :after_init do |site|
  name = site.config["site_icon"].to_s.strip
  next if name.empty?

  dir = File.join(site.source, "assets", "logos")
  src = File.join(dir, name)
  unless File.file?(src)
    Jekyll.logger.warn("SiteIcon:", "assets/logos/#{name} not found; keeping the theme's icon settings")
    next
  end

  stem = File.basename(name, ".*")
  ext = File.extname(name).downcase
  touch = File.join(dir, "#{stem}-180.png")

  if !File.file?(touch) && %w[.png .jpg .jpeg .webp].include?(ext)
    magick = %w[magick convert].map { |c| ENV["PATH"].split(File::PATH_SEPARATOR).map { |d| File.join(d, c) }.find { |p| File.executable?(p) } }.compact.first
    if magick
      system(magick, src, "-resize", "180x180^", "-gravity", "center", "-extent", "180x180", touch)
      Jekyll.logger.info("SiteIcon:", "made assets/logos/#{stem}-180.png") if File.file?(touch)
    end
  end

  site.config["icon"] = "../logos/#{name}" # the theme prefixes /assets/img/
  if File.file?(touch)
    site.config["apple_touch_icon"] = "/assets/logos/#{stem}-180.png"
  else
    site.config["apple_touch_icon"] = nil
    Jekyll.logger.warn("SiteIcon:", "no assets/logos/#{stem}-180.png: export a 180×180 PNG for phone home screens")
  end
end
