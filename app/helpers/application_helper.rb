# Methods added to this helper will be available to all templates in the application.
module ApplicationHelper
  # for feed
  def message_url(args)
  end

  def site_name_link(options = {})
    if options[:text]
      text = options[:text]
    else
      text = self.site_name(options)
    end
    url = root_url
    return link_to(text, url, :class => 'sitename')
  end

  def site_name(options = {})
    if options[:length]
      return self.pre_truncate(SITE_NAME,
          :length => options[:length])
    else
      return SITE_NAME
    end
  end

  def pre_truncate(text, options = {})
    options[:length] ||= 30
    if text.size > options[:length]
      return '..' + text[(text.size - options[:length] + 2)..-1]
    else
      return text
    end
  end

  def show_flash(type = nil)
    if flash[:warning] or flash[:notice] or flash[:error] or (type and flash[type])
      render :partial => 'application/flash',
          :locals => { :flash => flash, :type => type }
    end
  end

  def link_to_type(type, name, url)
    link_to(image_tag(type + ".png"), url, :class => "typeimg") +
    '<div class="belowtype">' + link_to('[' + name + ']', url) + '</div>'
  end
end
