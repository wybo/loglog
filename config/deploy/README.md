# LogLog on the server

LogLog runs on logilogi.org next to LogiLogi (see its config/deploy/README.md,
whose Ruby, gems and conventions it shares), as https://log.logilogi.org/.

| What | Where |
| --- | --- |
| Checkout | /var/www/loglog (receive.denyCurrentBranch updateInstead) |
| Settings | ~/.config/loglog/production.env (see production.env.example) |
| Database | /var/www/loglog/storage/production.sqlite3 |
| Service | `loglog` (systemd user service of wybo), Puma on 127.0.0.1:3304 |
| Backups | ~/backup/logilogi/loglog_production-*.sqlite3.gz (by /etc/cron.daily/logilogi-backup of LogiLogi) |
| Apps | enll, frll, esll: one for each language of LogiLogi |

Deploy from a development checkout with `bin/deploy` (pushes the current
branch, then runs `bin/server-update`, which installs the gems, prepares the
database and restarts the service).

## Setting it up

### 1. The checkout (as wybo)

    mv /var/www/loglog /var/www/z-old-loglog      # the Capistrano install of 2009
    git init -b main /var/www/loglog
    git -C /var/www/loglog config receive.denyCurrentBranch updateInstead

Push the code (`bin/deploy` from a development checkout, which fails at the
end the first time), then:

    mkdir -p ~/.config/loglog && chmod 700 ~/.config/loglog
    cp /var/www/loglog/config/deploy/production.env.example ~/.config/loglog/production.env
    chmod 600 ~/.config/loglog/production.env
    # fill in SECRET_KEY_BASE (openssl rand -hex 64)

    cd /var/www/loglog
    cp config/config.rb.tmpl config/config.rb
    bin/server-update            # installs the gems, creates the database

    mkdir -p ~/.config/systemd/user
    cp config/deploy/loglog.service ~/.config/systemd/user/
    systemctl --user daemon-reload && systemctl --user enable --now loglog
    curl -sI http://127.0.0.1:3304/ | head -1

### 2. The apps

One for each language of LogiLogi; each prints its API key:

    set -a; . ~/.config/loglog/production.env; set +a
    export PATH=$HOME/.rubies/ruby-4.0.10/bin:$PATH
    bin/rails apps:create NAME=enll EMAIL=foundation-en@logilogi.org
    bin/rails apps:create NAME=frll EMAIL=foundation-fr@logilogi.org
    bin/rails apps:create NAME=esll EMAIL=foundation-es@logilogi.org

(`bin/rails apps:list` shows them again, `apps:regenerate_key NAME=..` makes a
new key.)

### 3. lighttpd and the certificate (root)

Add `lighttpd.conf` from here to /etc/lighttpd/lighttpd.conf, inside the
`$SERVER["socket"] == "38.242.213.121:443"` block, next to the LogiLogi vhosts.
Let's Encrypt checks the host through it (it follows the redirect of port 80
to https, and doesn't mind the certificate), so then the certificate of
LogiLogi gets log.logilogi.org too:

    sudo lighttpd -tt -f /etc/lighttpd/lighttpd.conf && sudo systemctl reload lighttpd
    sudo certbot certonly --webroot -w /var/www/html --cert-name logilogi-web --expand \
      -d en.logilogi.org -d en.manta.logilogi.org -d www.logilogi.org \
      -d fr.logilogi.org -d fr.manta.logilogi.org -d es.logilogi.org -d es.manta.logilogi.org \
      -d de.logilogi.org -d dbr.logilogi.org -d nl.logilogi.org -d log.logilogi.org
    sudo systemctl reload lighttpd

### 4. LogiLogi sends its messages

In config/config.rb of each LogiLogi checkout (/var/www/logilogi-xx), with
the app and the key of its language:

    :use_log_log => true,
    :log_log_site => 'https://log.logilogi.org/apps/enll',
    :log_log_api_key => '<the key of enll>',

then load the settings and restart:

    bin/rails config:update && systemctl --user restart logilogi@xx

The RSS links on the sites then point to the feeds of LogLog.

### 5. The cron job

Add the lines of `crontab` from here to the crontab of wybo (`crontab -e`).
