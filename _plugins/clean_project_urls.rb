# frozen_string_literal: true

# Clean project URLs
# ------------------
# Project files keep a number prefix locally (e.g. _projects/8_cruise_control.md) to keep the folder tidy,
# but the public address drops it and uses hyphens:
#
#   _projects/8_cruise_control.md  ->  /projects/cruise-control/
#
# A `slug:` or `permalink:` in a project's front matter still wins.
# The old numbered address (/projects/8_cruise_control/) is kept as a small page that forwards to the new
# one, so links already shared or indexed by search engines keep working. These pages are left out of the
# sitemap and marked noindex.

module CleanProjectUrls
  def self.clean(basename)
    basename.sub(/\A\d+[_-]/, "").tr("_", "-").downcase
  end

  class Redirect < Jekyll::PageWithoutAFile
    def initialize(site, from_dir, to_url)
      super(site, site.source, from_dir, "index.html")
      self.data = { "layout" => nil, "sitemap" => false }
      target = site.baseurl.to_s + to_url
      absolute = site.config["url"].to_s + target
      self.content = <<~HTML
        <!doctype html>
        <html lang="en">
        <head>
          <meta charset="utf-8">
          <title>Page moved</title>
          <link rel="canonical" href="#{absolute}">
          <meta name="robots" content="noindex">
          <meta http-equiv="refresh" content="0; url=#{target}">
          <script>location.replace("#{target}" + location.hash);</script>
        </head>
        <body><p>This page has moved to <a href="#{target}">#{target}</a>.</p></body>
        </html>
      HTML
    end
  end

  class Generator < Jekyll::Generator
    priority :highest

    def generate(site)
      projects = site.collections["projects"]
      return unless projects

      projects.docs.each do |doc|
        next if doc.data["permalink"]

        base = doc.basename_without_ext
        clean = CleanProjectUrls.clean(base)
        next if clean == base

        old_url = doc.url
        doc.data["slug"] = clean
        doc.instance_variable_set(:@url, nil) # the URL is cached; rebuild it with the new slug
        next if doc.url == old_url

        site.pages << Redirect.new(site, old_url.sub(%r{/\z}, ""), doc.url)
      end
    end
  end
end
