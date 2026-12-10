class UserReservationsController < ApplicationController
  before_action :require_login

  def index
    reservations = current_user.reservations.includes(event_session: :event)
    @upcoming_reservations = reservations
      .select { |reservation| reservation.event_session.start_at >= Time.current }
      .sort_by { |reservation| reservation.event_session.start_at }
    @past_reservations = reservations
      .select { |reservation| reservation.event_session.start_at < Time.current }
      .sort_by { |reservation| reservation.event_session.start_at }
      .reverse
  end

  def destroy
    reservation = current_user.reservations.find(params[:id])
    reservation.destroy!
    redirect_to my_reservations_path, notice: "予約をキャンセルしました"
  end
end
