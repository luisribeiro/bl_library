Devise.setup do |config|
  config.secret_key = Rails.application.credentials.secret_key_base || 'devise_secret_key'
  config.navigational_formats = []
  config.mailer = 'Devise::Mailer'
end

