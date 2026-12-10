class ReservationReminderMailer < ApplicationMailer
  def reminder
    @reservation = params.fetch(:reservation)
    @event_session = @reservation.event_session
    @event = @event_session.event

    mail(
      to: @reservation.user.email,
      subject: "【Event Booking】明日のイベント開催をお知らせします"
    )
  end
end
