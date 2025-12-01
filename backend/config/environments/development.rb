require 'active_support/core_ext/integer/time'

Rails.application.configure do
  config.enable_reloading = true

  config.eager_load = false

  config.consider_all_requests_local = true

  config.server_timing = true

  config.action_controller.perform_caching = true
  config.cache_store = :redis_cache_store, {
    url: ENV.fetch('REDIS_CACHE_URL', ENV.fetch('REDIS_URL', 'redis://redis:6379/0')),
    expires_in: 30.minutes
  }

  config.active_support.deprecation = :log

  config.active_record.migration_error = :page_load

  config.active_record.verbose_query_logs = true

  config.active_record.query_log_tags_enabled = true

  config.action_mailer.raise_delivery_errors = true
  config.action_mailer.perform_caching = false
  config.action_mailer.perform_deliveries = true
  config.action_mailer.delivery_method = :resend
  config.action_mailer.default_url_options = { host: 'localhost', port: 3000 }
end
