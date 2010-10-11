require 'mongrel_cluster/recipes'

set :application, "loglog"
set :repository,  "https://logilogi.svn.sourceforge.net/svnroot/logilogi/projects/loglog/trunk"

# If you aren't deploying to /u/apps/#{application} on the target
# servers (which is the default), you can specify the actual location
# via the :deploy_to variable:

set :deploy_to, "/var/www/#{application}"

set :runner, "www-data"
set :remote_user, "wybo"
set :keep_releases, 5

default_run_options[:pty] = true

# If you aren't using Subversion to manage your source code, specify
# your SCM below:
# set :scm, :subversion

role :app, "log.logilogi.org"
role :web, "log.logilogi.org"
role :db,  "log.logilogi.org", :primary => true
