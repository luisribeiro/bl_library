# frozen_string_literal: true

class Task < ApplicationRecord
  belongs_to :user

  enum :status, {
    todo: 'todo',
    doing: 'doing',
    done: 'done'
  }

  validates :title, presence: true
  validates :status, presence: true
  validates :due_date, presence: true

  def belongs_to_user?(user_id)
    self.user_id == user_id
  end
end
