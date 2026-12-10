class SendReservationRemindersJob < ApplicationJob
  queue_as :default

  def perform(date: Date.current)
    target_date = date + 1.day
    reservations = Reservation
      .where(reminder_sent_at: nil)
      .joins(:event_session)
      .where(event_sessions: {
        start_at: target_date.beginning_of_day...target_date.end_of_day
      })
      .includes(:user, event_session: :event)

    reservations.find_each do |reservation|
      reservation.with_lock do
        next if reservation.reminder_sent_at.present?

        ReservationReminderMailer
          .with(reservation: reservation)
          .reminder
          .deliver_now
        reservation.update!(reminder_sent_at: Time.current)
      end
    end
  end
end
