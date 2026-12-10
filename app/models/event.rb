class Event < ApplicationRecord
  has_many :event_sessions, -> { order(:start_at) }, dependent: :destroy
  has_many :favorites, as: :favoritable, dependent: :destroy

  validates :event_id, presence: true, uniqueness: true
  validates :name, presence: true

  def total_capacity
    event_sessions.sum(&:capacity)
  end

  def total_remaining_capacity
    event_sessions.sum(&:remaining_capacity)
  end
end
