atom_feed do |feed|
  feed.title(@title)
  if @messages.empty?
    feed.updated(Time.now)
  else
    feed.updated(@messages.first.created_at)
  end
  feed.link "rel" => "self",
      "href" => url_for(:only_path => false, :format => 'atom')
  feed.link "rel" => "alternate",
      "href" => url_for(:only_path => false)

  @messages.each do |message|
    feed.entry(message, :url => message.url) do |entry|
      entry.title(message.title)
      entry.content(message.text + '...', :type => 'text')

#      entry.categories do |categories|
#        message.tags.each do |tag|
#          categories.category(:term => tag)
#        end
#      end

      entry.author do |author|
        author.name(message.author)
      end
    end
  end
end
