class Borrowing < ApplicationRecord
  belongs_to :user
  belongs_to :book

  validates :borrowed_at, presence: true
  validates :due_date, presence: true

  scope :active, -> { where(returned_at: nil) }
  scope :overdue, -> { active.where(due_date: ...Time.current) }
  scope :due_today, -> { active.where(due_date: Time.current.all_day) }

  def active?
    returned_at.nil?
  end

  def overdue?
    active? && due_date < Time.current
  end
end
