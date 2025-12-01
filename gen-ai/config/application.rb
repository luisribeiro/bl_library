require_relative 'boot'

require 'rails'
require 'active_model/railtie'
require 'active_job/railtie'
require 'active_record/railtie'
require 'action_controller/railtie'
require 'action_mailer/railtie'
require 'rails/test_unit/railtie'

Bundler.require(*Rails.groups)

module TaskManagement
  class Application < Rails::Application
    config.load_defaults 7.2
    config.api_only = true

    Rails.autoloaders.main.ignore(
      "#{config.root}/app/domain",
      "#{config.root}/app/application",
      "#{config.root}/app/infrastructure"
    )

    config.autoload_once_paths += %W[#{config.root}/app/domain
                                      #{config.root}/app/application
                                      #{config.root}/app/infrastructure]

    config.middleware.use Rack::Cors do
      allow do
        origins '*'
        resource '*',
                 headers: :any,
                 methods: [:get, :post, :put, :patch, :delete, :options, :head]
      end
    end

    config.middleware.use ActionDispatch::Cookies
    config.middleware.use ActionDispatch::Session::CookieStore, key: '_task_management_session'
  end
end
