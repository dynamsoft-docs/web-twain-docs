# _plugins/copy_markdown.rb
#
# Publishes a plain-Markdown copy of each content page so llms.txt (and similar
# llms*.txt files) can link to Markdown versions of every page, e.g.
# https://www.dynamsoft.com/web-twain/docs/general-usage/index.md
#
# A verbatim copy of the source file is not enough: its links are either
# repo-relative (/_articles/foo.md), relative (./foo.md), or unrendered Liquid
# ({{site.general-usage}}...). None of those resolve on the published site.
# This plugin snapshots each page's Markdown AFTER Jekyll has resolved links:
#   - jekyll-relative-links (a :lowest generator) already rewrote
#     /_articles/foo.md and ./foo.md into the canonical site URL
#     (/web-twain/docs/foo.html) inside doc.content;
#   - in :pre_render we run the content through Liquid once more, so {{site.*}}
#     links are expanded too;
#   - we then rewrite canonical .../foo.html links into their full .md URLs so
#     the published Markdown stays self-contained;
#   - we add the web address of the page or section under each # and ## heading
#     ("Page: https://.../foo.html#section"), because AI tools split pages into
#     passages and would otherwise not know where a passage came from.
# The original YAML front matter is preserved as-is. Links inside inline HTML
# (<a href="...">) and image/asset links are intentionally left untouched.
#
# The snapshot is taken in :pre_render (where the resolved Markdown still
# exists) and written to disk only in :site :post_write, after Jekyll has
# cleaned the destination folder; extra files written earlier would be pruned
# as orphans.
#
# Which pages/collections are published, and the URL base, come from
# _config.yml:
#
#   copy_markdown_advanced:
#     enabled: true
#     collections: ["articles"]   # array of collection labels, or true = all
#     pages: false                # also publish top-level Markdown pages
#     exclude: ["README.md"]      # optional: path names or directory prefixes to skip
#     full_url: ""                # optional; defaults to site.docFullPath, then url + baseurl
#
# The plugin is inert unless the copy_markdown_advanced block is present and enabled.
require 'fileutils'
require 'kramdown'
require 'kramdown-parser-gfm'

module CopyMarkdownForLlm
  KEY = 'copy_markdown_advanced'
  MD_EXTENSIONS = %w[.md .markdown].freeze

  # "collection-doc:path" or "page:path" => rendered Markdown (front matter + body)
  BUFFER = {}

  module_function

  def plugin_config(site)
    cfg = site.config[KEY]
    cfg.is_a?(Hash) ? cfg : {}
  end

  def enabled?(site)
    cfg = plugin_config(site)
    return false if cfg.empty?

    cfg.fetch('enabled', true)
  end

  def markdown?(item)
    MD_EXTENSIONS.include?(File.extname(item.relative_path).downcase)
  end

  def excluded?(site, relative_path)
    patterns = plugin_config(site)['exclude']
    return false unless patterns

    Array(patterns).any? do |pat|
      pat = pat.to_s.sub(%r{/+\z}, '')
      relative_path == pat || relative_path.start_with?("#{pat}/") || File.basename(relative_path) == pat
    end
  end

  def collection_enabled?(site, label)
    value = plugin_config(site)['collections']
    return false if value.nil? || value == false

    value == true || Array(value).map(&:to_s).include?(label.to_s)
  end

  # Is this document/page a Markdown page we should publish a .md copy of?
  def process?(site, item)
    relative_path = item.relative_path.tr('\\', '/')
    return false unless markdown?(item)
    return false if excluded?(site, relative_path)

    if item.respond_to?(:collection) && item.collection
      collection_enabled?(site, item.collection.label)
    else
      !!plugin_config(site)['pages']
    end
  end

  # Absolute base used for the rewritten links (read from config, nothing
  # hard-coded): copy_markdown.full_url > docFullPath > url + baseurl.
  def link_bases(site)
    full = plugin_config(site)['full_url'].to_s
    full = site.config['docFullPath'].to_s if full.empty?
    full = "#{site.config['url']}#{site.config['baseurl']}" if full.empty?
    full = full.sub(%r{/+\z}, '')
    root = site.config['baseurl'].to_s.sub(%r{/+\z}, '')
    [full, root]
  end

  # Root-relative URL of every published page that Jekyll serves from a
  # directory ("/", "/parameters/", …) mapped to the .md URL of its copy. A page
  # whose basename is "index" gets a directory URL instead of "…/index.html"
  # (see Jekyll::Page#template), so it never matches the ".html" rule below and
  # needs its own mapping. Only pages we actually publish are listed, so links
  # never point at a .md copy that will not be written.
  def index_url_map(site)
    items = site.pages.dup
    site.collections.each_value { |collection| items.concat(collection.docs) }

    items.each_with_object({}) do |item, map|
      next unless process?(site, item)

      url = item.url.to_s
      map[url] = "#{url}index.md" if url.end_with?('/')
    end
  end

  # Rewrite an internal docs URL (…/foo.html, or the directory form …/foo/ of an
  # index page, in either its root-absolute or full-URL shape) to the .md form.
  # Anything else is returned unchanged; a "#fragment" is preserved.
  def to_full_md(dest, full_base, root_base, index_url_map)
    rel =
      if !root_base.empty? && dest.start_with?("#{root_base}/")
        dest.sub(%r{\A#{Regexp.escape(root_base)}}, '')
      elsif !full_base.empty? && dest.start_with?("#{full_base}/")
        dest.sub(%r{\A#{Regexp.escape(full_base)}}, '')
      end
    return dest unless rel

    path, fragment = rel.split('#', 2)
    md = if path =~ /\.html\z/i
           path.sub(/\.html\z/i, '') + '.md'
         else
           index_url_map[path]
         end
    return dest unless md

    output = "#{full_base.empty? ? root_base : full_base}#{md}"
    fragment ? "#{output}##{fragment}" : output
  end

  # Every heading of a parsed kramdown tree, in document order.
  def headings(element)
    element.children.flat_map do |child|
      child.type == :header ? [child] : headings(child)
    end
  end

  # Add "Page: <web address>" under each # and ## heading. kramdown finds the
  # headings and builds their ids, exactly as for the HTML page, so "#" lines in
  # code samples are ignored and the #fragments match the published page.
  def add_section_links(site, content, page_url)
    options = Jekyll::Utils.symbolize_hash_keys(site.config['kramdown'] || {})
    document = Kramdown::Document.new(content, options)
    converter = Kramdown::Converter::Html.send(:new, document.root, document.options)
    lines = content.lines
    links = {}

    headings(document.root).each_with_index do |heading, position|
      # Ids are numbered when they repeat, so build them for every level.
      id = heading.attr['id'] || converter.generate_id(heading.options[:raw_text])
      level = heading.options[:level]
      row = heading.options[:location].to_i - 1
      next if level > 2 || row.negative? || lines[row] !~ /\A {0,3}\#{1,2}(?!#)/

      links[row] = position.zero? && level == 1 ? page_url : "#{page_url}##{id}"
    end

    lines.each_with_index.map do |line, row|
      next line unless links[row]

      newline = line.end_with?("\r\n") ? "\r\n" : "\n"
      "#{line.chomp}#{newline}#{newline}Page: #{links[row]}#{newline}"
    end.join
  end

  # @return [String, nil] final Markdown (original front matter + body), or nil.
  def snapshot(site, item, payload)
    source_path = File.join(site.source, item.relative_path)
    return nil unless File.exist?(source_path)

    full_base, root_base = link_bases(site)
    index_urls = index_url_map(site)

    # Keep the original YAML front matter byte-for-byte.
    raw = File.binread(source_path).force_encoding('UTF-8')
    front_matter = raw[/\A---\s*\n.*?\n---\s*\n+/m] || ''

    # doc.content already has its .md/relative links resolved by
    # jekyll-relative-links; expand the remaining {{ }} / {% %} via Liquid.
    content = item.content.to_s
    if item.respond_to?(:render_with_liquid?) && item.render_with_liquid?
      registers = { :site => site, :page => payload.is_a?(Hash) ? payload['page'] : nil }
      content = site.liquid_renderer.file(item.path).parse(content).render!(payload, :registers => registers)
    end

    # Canonical site links -> full .md links, for Markdown links only. Links in
    # inline HTML (<a href="...">) are intentionally left untouched.
    content = content.gsub(%r{(\]\()([^)\s]+)}) do
      head = Regexp.last_match(1)
      dest = Regexp.last_match(2)
      "#{head}#{to_full_md(dest, full_base, root_base, index_urls)}"
    end

    page_url = "#{full_base.empty? ? root_base : full_base}#{item.url}"
    front_matter + add_section_links(site, content, page_url)
  end

  # Filesystem path of the .md copy inside site.dest (mirrors the .html page URL).
  def dest_path(site, item)
    url = item.url.to_s
    relative =
      if url =~ /\.html\z/i
        url.sub(/\.html\z/i, '') + '.md'
      elsif url.end_with?('/')
        # A page whose basename is "index" is served from its directory
        # ("/parameters/" rather than "/parameters/index.html"), so its copy is
        # that directory's index.md — matching the rewrite in to_full_md.
        "#{url}index.md"
      end
    return nil unless relative

    File.join(site.dest, relative.sub(%r{\A/+}, ''))
  end

  def buffer_key(item)
    kind = item.respond_to?(:collection) && item.collection ? 'collection' : 'page'
    "#{kind}:#{item.relative_path.tr('\\', '/')}"
  end
end

# Take the snapshot while the fully-resolved Markdown still exists (before the
# document/page is converted to HTML).
def copy_markdown_pre_render(item, payload)
  return unless item.respond_to?(:site) && CopyMarkdownForLlm.enabled?(item.site)
  return unless CopyMarkdownForLlm.process?(item.site, item)

  content = CopyMarkdownForLlm.snapshot(item.site, item, payload)
  CopyMarkdownForLlm::BUFFER[CopyMarkdownForLlm.buffer_key(item)] = content if content
end

Jekyll::Hooks.register :documents, :pre_render do |doc, payload|
  copy_markdown_pre_render(doc, payload)
end

Jekyll::Hooks.register :pages, :pre_render do |page, payload|
  copy_markdown_pre_render(page, payload)
end

# Write the .md copies after Jekyll has cleaned the destination folder.
Jekyll::Hooks.register :site, :post_write do |site|
  next unless CopyMarkdownForLlm.enabled?(site)

  items = site.pages.dup
  site.collections.each_value { |collection| items.concat(collection.docs) }

  items.each do |item|
    next unless CopyMarkdownForLlm.process?(site, item)

    content = CopyMarkdownForLlm::BUFFER.delete(CopyMarkdownForLlm.buffer_key(item))
    next unless content

    path = CopyMarkdownForLlm.dest_path(site, item)
    next unless path

    FileUtils.mkdir_p(File.dirname(path))
    File.binwrite(path, content)
  end
end
