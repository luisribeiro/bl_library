# frozen_string_literal: true

class User < ApplicationRecord
  extend Devise::Models

  devise :database_authenticatable, :registerable,
         :recoverable, :validatable

  include DeviseTokenAuth::Concerns::User

  has_many :tasks, dependent: :destroy

  validates :name, presence: true
end
