class SchedulesController < ApplicationController
  before_action :require_login
  before_action :set_date
  before_action :set_schedule, only: %i[update destroy]

  def show
    @schedule = if params[:edit].present?
      current_user.personal_schedules.find(params[:edit])
    else
      PersonalSchedule.new(start_at: @date.in_time_zone.change(hour: 9))
    end
    load_day_items
  end

  def create
    @schedule = current_user.personal_schedules.new(schedule_params)
    if @schedule.save
      redirect_to schedule_path(date: @schedule.start_at.to_date), notice: "予定を保存しました"
    else
      load_day_items
      render :show, status: :unprocessable_entity
    end
  end

  def update
    if @schedule.update(schedule_params)
      redirect_to schedule_path(date: @schedule.start_at.to_date), notice: "予定を更新しました"
    else
      load_day_items
      render :show, status: :unprocessable_entity
    end
  end

  def destroy
    @schedule.destroy!
    redirect_to schedule_path(date: @date), notice: "予定を削除しました"
  end

  private

  def set_date
    @date = Date.parse(params[:date].to_s)
  rescue Date::Error
    redirect_to calendar_path
  end

  def set_schedule
    @schedule = current_user.personal_schedules.find(params[:id])
  end

  def schedule_params
    params.require(:personal_schedule).permit(:title, :start_at, :memo)
  end

  def load_day_items
    day_range = @date.beginning_of_day..@date.end_of_day
    @personal_schedules = current_user.personal_schedules
      .where(start_at: day_range)
      .order(:start_at)
    @reservations = current_user.reservations
      .includes(event_session: :event)
      .joins(:event_session)
      .where(event_sessions: { start_at: day_range })
      .sort_by { |reservation| reservation.event_session.start_at }
  end
end
