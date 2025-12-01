class PasswordResetEmailJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    user = User.find(user_id)
    raw_token = user.send(:set_reset_password_token)
    Devise::Mailer.reset_password_instructions(user, raw_token).deliver_now
  rescue ActiveRecord::RecordNotFound => e
    Rails.logger.error("PasswordResetEmailJob: User #{user_id} not found - #{e.message}")
    raise
  rescue StandardError => e
    Rails.logger.error("PasswordResetEmailJob: Error sending email to user #{user_id} - #{e.message}")
    raise
  end
end
