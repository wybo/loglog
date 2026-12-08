# LogLog

Messages from your application to your users: LogiLogi sends what happens on
its sites (new logis, remarks, links, ...) to channels here, which can be read
as Atom feeds and as daily, weekly and monthly plain-text periodicals.

    /apps/<app>/channels/<channel>/feed.atom
    /apps/<app>/channels/<channel>/periods/<daily|weekly|monthly>.txt

Apps send their messages with ActiveResource (`POST /apps/<app>/messages.json`),
with their API key as the user name of HTTP Basic authentication. Channels are
created by the first message that is sent to them.

Rails 8.1 on Ruby 4.0.10 (the same versions as LogiLogi), with SQLite.

    bin/setup                     # or: bundle install && bin/rails db:prepare
    bin/rails apps:create NAME=enll EMAIL=foundation@logilogi.org   # prints the API key
    bin/rails server
    bin/rails test                # COVERAGE=1 for a coverage report
    bin/rubocop && bin/brakeman

The names and texts of the site are in `config/config.rb` (copied from
`config/config.rb.tmpl`). Deploying: see `config/deploy/README.md`.

Copyright (c) 2009-2026 The LogiLogi Foundation, licensed under the Affero GPL v3.
