require "test_helper"

class SendReservationRemindersJobTest < ActiveJob::TestCase
  setup do
    @user = User.create!(
      student_num: "JS2541",
      name: "前日太郎",
      email: "tomorrow@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    @event_session = event_sessions(:job_fair_tokyo)
  end

  test "sends only one reminder for tomorrow's reservation" do
    base_date = @event_session.start_at.to_date - 1.day
    reservation = Reservation.create!(user: @user, event_session: @event_session)

    assert_difference "ActionMailer::Base.deliveries.size", 1 do
      SendReservationRemindersJob.perform_now(date: base_date)
    end
    assert reservation.reload.reminder_sent_at.present?

    assert_no_difference "ActionMailer::Base.deliveries.size" do
      SendReservationRemindersJob.perform_now(date: base_date)
    end
  end

  test "does not remind for reservations on other dates" do
    reservation = Reservation.create!(user: @user, event_session: @event_session)

    assert_no_difference "ActionMailer::Base.deliveries.size" do
      SendReservationRemindersJob.perform_now(date: @event_session.start_at.to_date)
    end
    assert_nil reservation.reload.reminder_sent_at
  end
end
