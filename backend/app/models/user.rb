class User < ApplicationRecord
  include Devise::JWT::RevocationStrategies::JTIMatcher

  devise :database_authenticatable, :registerable,
         :recoverable, :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: self

  enum :role, { member: 0, librarian: 1 }

  has_many :borrowings, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :role, presence: true

  def self.jwt_revoked?(payload, user)
    return true unless payload['jti']

    cached_jti = CacheService.fetch(
      CacheService.user_jti_key(user.id),
      expires_in: CacheService::JWT_TTL
    ) { user.jti }

    payload['jti'] != cached_jti
  end

  def self.revoke_jwt(_payload, user)
    user.update!(jti: SecureRandom.uuid)
    CacheService.delete(CacheService.user_jti_key(user.id))
  end

  def jwt_payload
    { 'role' => role }
  end

  protected

  def set_reset_password_token
    raw = format('%06d', SecureRandom.random_number(1_000_000))
    enc = Devise.token_generator.digest(self.class, :reset_password_token, raw)
    self.reset_password_token = enc
    self.reset_password_sent_at = Time.now.utc
    save(validate: false)
    raw
  end
end
