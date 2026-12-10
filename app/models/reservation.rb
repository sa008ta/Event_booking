class Reservation < ApplicationRecord
  belongs_to :user
  belongs_to :event_session

  validates :event_session_id,
    uniqueness: { scope: :user_id, message: "すでにこの開催回を予約しています" }
end
