class CalendarsController < ApplicationController
  before_action :require_login

  def show
    @month = parse_month(params[:month])
    month_range = @month.beginning_of_month.beginning_of_day..@month.end_of_month.end_of_day
    @schedules = current_user.personal_schedules.where(start_at: month_range)
    @reservations = current_user.reservations
      .includes(event_session: :event)
      .joins(:event_session)
      .where(event_sessions: { start_at: month_range })
  end

  private

  def parse_month(value)
    Date.strptime(value.to_s, "%Y-%m")
  rescue Date::Error
    Date.current
  end
end
