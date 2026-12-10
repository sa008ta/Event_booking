class UserReservationsController < ApplicationController
  before_action :require_login

  def index
    reservations = current_user.reservations.includes(event_session: :event)
    @upcoming_reservations = reservations
      .select { |reservation| reservation.event_session.start_at >= Time.current }
      .then { |items| sort_reservations(items) }
    @past_reservations = reservations
      .select { |reservation| reservation.event_session.start_at < Time.current }
      .then { |items| sort_reservations(items) }
  end

  def destroy
    reservation = current_user.reservations.find(params[:id])
    reservation.destroy!
    redirect_to my_reservations_path, notice: "予約をキャンセルしました"
  end

  private

  def sort_reservations(reservations)
    case params[:sort]
    when "event_date_desc"
      reservations.sort_by { |reservation| reservation.event_session.start_at }.reverse
    when "reserved_oldest"
      reservations.sort_by(&:created_at)
    when "reserved_newest"
      reservations.sort_by(&:created_at).reverse
    else
      reservations.sort_by { |reservation| reservation.event_session.start_at }
    end
  end
end
