class EventSession < ApplicationRecord
  belongs_to :event
  has_many :reservations, dependent: :destroy

  validates :start_at, presence: true
  validates :capacity, presence: true, numericality: { greater_than: 0 }
  validates :location, presence: true
end
