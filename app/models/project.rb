class Project < ApplicationRecord
  belongs_to :user
  has_many :requirements, dependent: :destroy
  has_many :estimates, dependent: :destroy
  has_many :messages, dependent: :destroy
  
  validates :title, presence: true
  
  enum :status, { pending: 0, in_progress: 1, completed: 2 }, default: :pending
  
  scope :recent, -> { order(created_at: :desc) }
end
