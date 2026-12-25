# frozen_string_literal: true
#
# Builds the site in two languages from one `jekyll build` or `jekyll serve`.
#
# The English site comes from `_posts` and `_tabs` and is served at the root.
# Once it is written, a second pass builds the French site from `_fr/_posts` and
# `_fr/_tabs` into `<destination>/fr`, using the overrides in `_config.fr.yml`.
#
# A page and its translation share the same file name. Each document receives
# `translated`, which the language switch uses to choose its target.

module Bilingual
  DIR = "fr"
  OVERRIDES = "_config.fr.yml"
  SOURCES = { "en" => "", "fr" => "_fr" }.freeze

  module_function

  def french?(site)
    site.config["bilingual_pass"] == DIR
  end

  def build_french(main)
    overrides = SafeYAML.load_file(main.in_source_dir(OVERRIDES))
    config = Jekyll::Utils.deep_merge_hashes(main.config, overrides)
    config["bilingual_pass"] = DIR
    config["destination"] = File.join(main.dest, DIR)
    config["baseurl"] = "#{main.config["baseurl"]}/#{DIR}"
    config["include"] = main.config["include"] + [SOURCES["fr"]]

    site = Jekyll::Site.new(config)
    site.process
  ensure
    Jekyll.sites.delete(site) if site
  end
end

Jekyll::Hooks.register :site, :after_init do |site|
  # Keep the French pages while the English pass cleans the destination
  site.keep_files |= [Bilingual::DIR] unless Bilingual.french?(site)
end

Jekyll::Hooks.register :site, :post_read do |site|
  french = Bilingual.french?(site)
  site.data["categories"] = site.data["categories_fr"] if french

  other = Bilingual::SOURCES[french ? "en" : "fr"]
  %w(posts tabs).each do |label|
    site.collections[label].docs.each do |doc|
      file = site.in_source_dir(other, "_#{label}", File.basename(doc.path))
      doc.data["translated"] = File.file?(file)
    end
  end
end

Jekyll::Hooks.register :site, :post_write do |site|
  Bilingual.build_french(site) unless Bilingual.french?(site)
end
