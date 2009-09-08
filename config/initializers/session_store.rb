# Be sure to restart your server when you modify this file.

# Your secret key for verifying cookie session data integrity.
# If you change this key, all old sessions will become invalid!
# Make sure the secret is at least 30 characters and all random, 
# no regular words or you'll be exposed to dictionary attacks.
# ActionController::Base.session = {
#   :key         => '_log_log_session',
#   :secret      => 'b277dad33b4048e1623a42a3481a3d836546a37ba7f4d4f0318f24fafcab011c3d77cb40be51b149406754c115ad5c64ae5f0954151f4b8065e0539631267930'
# }

# Use the database for sessions instead of the cookie-based default,
# which shouldn't be used to store highly confidential information
# (create the session table with "rake db:sessions:create")

ActionController::Base.session_store = :active_record_store
