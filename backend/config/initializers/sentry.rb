Sentry.init do |config|
  config.dsn = ENV.fetch('SENTRY_DSN', nil)

  config.breadcrumbs_logger = %i[active_support_logger http_logger]

  config.send_default_pii = true

  config.traces_sample_rate = ENV.fetch('SENTRY_TRACES_SAMPLE_RATE', 1.0).to_f

  config.profiles_sample_rate = ENV.fetch('SENTRY_PROFILES_SAMPLE_RATE', 1.0).to_f

  config.environment = Rails.env
end
