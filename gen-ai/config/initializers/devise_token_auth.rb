DeviseTokenAuth.setup do |config|
  config.default_confirm_success_url = '/'
  config.default_password_reset_url = '/'
  config.enable_standard_devise_support = false
  config.token_lifespan = 2.weeks
  config.batch_request_buffer_throttle = 5.seconds
  config.change_headers_on_each_request = false
  config.check_current_password_before_update = :password
  config.send_confirmation_email = false
  config.require_client_password_reset_token = false
end
