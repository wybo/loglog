atom_feed do |feed|
  feed.title(@title)
  feed.updated((@messages.first.created_at))
  feed.link "rel" => "self",
      "href" => url_for(:only_path => false, :format => 'atom')
  feed.link "rel" => "alternate",
      "href" => url_for(:only_path => false)

  @messages.each do |message|
    feed.entry(message) do |entry|
      entry.title(message.title || message.kind)
      entry.link(message.url)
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
