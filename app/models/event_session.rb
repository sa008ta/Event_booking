class EventSession < ApplicationRecord
  belongs_to :event
  has_many :reservations, dependent: :destroy
  has_many :favorites, as: :favoritable, dependent: :destroy

  validates :start_at, presence: true
  validates :closing_date, presence: true
  validates :capacity, presence: true, numericality: { greater_than: 0 }
  validates :location, presence: true
  validate :closing_date_precedes_start_at

  def reserved_count
    reservations.size
  end

  def remaining_capacity
    [ capacity - reserved_count, 0 ].max
  end

  def full?
    remaining_capacity.zero?
  end

  def closed?
    closing_date <= Time.current
  end

  def reservable?
    !closed? && !full?
  end

  private

  def closing_date_precedes_start_at
    return if start_at.blank? || closing_date.blank? || closing_date < start_at

    errors.add(:closing_date, "は開催日時より前に設定してください")
  end
end
