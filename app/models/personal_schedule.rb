class PersonalSchedule < ApplicationRecord
  belongs_to :user

  validates :title, presence: { message: "タイトルを入力してください" }
  validates :start_at, presence: true
end
