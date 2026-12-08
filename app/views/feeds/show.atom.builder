atom_feed(root_url: app_channel_url(@app, @channel)) do |feed|
  feed.title(@title)
  feed.updated(@messages.first&.created_at || @channel.created_at || Time.current)

  @messages.each do |message|
    feed.entry(message, url: message.url.presence || app_channel_url(@app, @channel),
      published: message.created_at,
      updated: message.created_at) do |entry|
      entry.title(message.title.presence || message.kind || @channel.name)
      entry.content("#{message.text}...", type: "text")
      entry.author do |author|
        author.name(message.author.presence || @app.name)
      end
    end
  end
end
