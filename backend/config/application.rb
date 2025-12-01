require_relative 'boot'

require 'rails'
require 'active_model/railtie'
require 'active_job/railtie'
require 'active_record/railtie'
require 'action_controller/railtie'
require 'action_mailer/railtie'
require 'action_view/railtie'
require 'rails/test_unit/railtie'

Bundler.require(*Rails.groups)

module LibraryManagement
  class Application < Rails::Application
    config.load_defaults 8.0

    config.autoload_lib(ignore: %w[assets tasks])

    config.api_only = true

    Rails.autoloaders.main.ignore("#{root}/app/domain")
    Rails.autoloaders.main.ignore("#{root}/app/application")
    Rails.autoloaders.main.ignore("#{root}/app/infrastructure")

    config.generators do |g|
      g.test_framework :rspec
      g.fixture_replacement :factory_bot, dir: 'spec/factories'
    end

    config.time_zone = 'UTC'

    config.active_job.queue_adapter = :sidekiq
  end
end
