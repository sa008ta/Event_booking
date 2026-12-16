# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

initial_events = [
  {
    event_id: "job_fair",
    name: "就職説明会",
    description: "20社が集まる就職説明会です。",
    sessions: [
      [ "2027-01-23 10:00:00", "2027-01-16 23:59:00", 45, "東京ドーム", nil ],
      [ "2027-01-24 13:00:00", "2027-01-17 23:59:00", 50, "大阪会場", "大阪開催回です。" ]
    ]
  },
  {
    event_id: "school_information_session",
    name: "学校説明会",
    description: "学校のカリキュラムや入学までの流れを紹介します。",
    sessions: [
      [ "2027-02-10 13:00:00", "2027-02-03 23:59:00", 60, "本校キャンパス", nil ],
      [ "2027-02-11 18:00:00", "2027-02-04 23:59:00", 40, "オンライン", "オンライン開催回です。" ]
    ]
  },
  {
    event_id: "career_seminar",
    name: "キャリアセミナー",
    description: "就職活動の進め方と面接対策を学びます。",
    sessions: [
      [ "2027-02-20 15:00:00", "2027-02-13 23:59:00", 100, "オンライン", nil ],
      [ "2027-02-21 15:00:00", "2027-02-14 23:59:00", 80, "東京会場", nil ]
    ]
  }
]

initial_events.each do |attributes|
  sessions = attributes.delete(:sessions)
  event = Event.find_or_initialize_by(event_id: attributes[:event_id])
  event.assign_attributes(attributes)
  event.save!

  sessions.each do |start_at, closing_date, capacity, location, description|
    event.event_sessions.find_or_initialize_by(start_at: Time.zone.parse(start_at)).tap do |event_session|
      event_session.assign_attributes(
        closing_date: Time.zone.parse(closing_date),
        capacity: capacity,
        location: location,
        description: description
      )
      event_session.save!
    end
  end
end
