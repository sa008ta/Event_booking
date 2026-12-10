class EventSession < ApplicationRecord
  belongs_to :event
  has_many :reservations, dependent: :destroy
  has_many :favorites, as: :favoritable, dependent: :destroy

  validates :start_at, presence: true
  validates :capacity, presence: true, numericality: { greater_than: 0 }
  validates :location, presence: true

  def reserved_count
    reservations.size
  end

  def remaining_capacity
    [ capacity - reserved_count, 0 ].max
  end

  def full?
    remaining_capacity.zero?
  end
end
