module ApplicationHelper
  def site_name_link(options = {})
    link_to(options[:text] || site_name(options), root_url, class: "sitename")
  end

  def site_name(options = {})
    options[:length] ? pre_truncate(SITE_NAME, length: options[:length]) : SITE_NAME
  end

  # Cuts off the start of the text instead of the end
  def pre_truncate(text, options = {})
    length = options[:length] || 30
    (text.size > length) ? "..#{text[(text.size - length + 2)..]}" : text
  end

  def show_flash
    messages = flash.to_hash.slice("warning", "notice", "error")
    return if messages.empty?

    tag.div(safe_join(messages.map { |type, text| tag.p(text, class: type) }), class: "flash")
  end

  # A link with an icon of the type (rss, txt) above it
  def link_to_type(type, name, url)
    link_to(image_tag("#{type}.png", alt: name), url, class: "typeimg") +
      tag.div(link_to("[#{name}]", url), class: "belowtype")
  end
end
