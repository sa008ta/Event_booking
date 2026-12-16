class ReservationsController < ApplicationController
  before_action :require_login
  before_action :set_event_session

  def new
    @reservation = Reservation.new
    @reservation_error = reservation_error
  end

  def create
    @reservation = nil

    @event_session.with_lock do
      @reservation_error = reservation_error
      unless @reservation_error
        @reservation = current_user.reservations.create!(event_session: @event_session)
      end
    end

    if @reservation
      redirect_to home_path, notice: "予約が完了しました"
    else
      render :new, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    @reservation_error = "すでにこの開催回を予約しています"
    render :new, status: :unprocessable_entity
  end

  private

  def set_event_session
    @event_session = EventSession.includes(:event, :reservations).find(params[:event_session_id])
  end

  def reservation_error
    if @event_session.reservations.exists?(user: current_user)
      "すでにこの開催回を予約しています"
    elsif @event_session.closed?
      "募集締め切り後のため予約できません"
    elsif @event_session.reservations.count >= @event_session.capacity
      "満席のため予約できません"
    end
  end
end
