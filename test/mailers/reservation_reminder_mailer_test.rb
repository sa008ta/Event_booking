require "test_helper"

class ReservationReminderMailerTest < ActionMailer::TestCase
  test "reminder includes event details" do
    user = User.create!(
      student_num: "JS2540",
      name: "通知太郎",
      email: "reminder@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    reservation = Reservation.create!(
      user: user,
      event_session: event_sessions(:job_fair_tokyo)
    )

    email = ReservationReminderMailer.with(reservation: reservation).reminder

    assert_equal [ "reminder@example.com" ], email.to
    assert_includes email.subject, "明日のイベント"
    assert_includes email.html_part.body.to_s, "就職説明会"
    assert_includes email.html_part.body.to_s, "東京ドーム"
  end
end
