class Book < ApplicationRecord
  has_many :borrowings, dependent: :destroy

  validates :title, presence: true
  validates :author, presence: true
  validates :genre, presence: true
  validates :isbn, presence: true, uniqueness: true
  validates :total_copies, presence: true, numericality: { greater_than: 0 }
  validates :available_copies, presence: true, numericality: { greater_than_or_equal_to: 0 }

  scope :available, -> { where('available_copies > 0') }
  scope :search_by, ->(query) { where('title ILIKE :q OR author ILIKE :q OR genre ILIKE :q', q: "%#{query}%") }
end
