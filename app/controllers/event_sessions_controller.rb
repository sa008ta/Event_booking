class EventSessionsController < ApplicationController
  before_action :require_login

  def index
    @event = Event
      .includes(:event_sessions)
      .find_by!(event_id: params[:event_id])
    @event_sessions = sort_sessions(filtered_sessions.includes(:reservations))
  end

  private

  def sort_sessions(sessions)
    case params[:sort]
    when "remaining_capacity"
      sessions.to_a.sort_by { |session| -session.remaining_capacity }
    when "capacity_desc"
      sessions.reorder(capacity: :desc, start_at: :asc)
    when "latest"
      sessions.reorder(start_at: :desc)
    else
      sessions.reorder(:start_at)
    end
  end

  def filtered_sessions
    sessions = @event.event_sessions
    sessions = sessions.where("location LIKE ?", "%#{location_filter}%") if location_filter.present?
    sessions = sessions.where("start_at >= ?", start_date_filter.beginning_of_day) if start_date_filter
    sessions = sessions.where("start_at < ?", (end_date_filter + 1.day).beginning_of_day) if end_date_filter
    sessions = sessions.where(
      start_at: month_filter.beginning_of_month...month_filter.next_month.beginning_of_month
    ) if month_filter
    sessions = sessions.where("DAYOFWEEK(start_at) = ?", weekday_filter + 1) if weekday_filter
    sessions = sessions.where("capacity >= ?", minimum_capacity) if minimum_capacity
    return sessions if search_keyword.blank?

    pattern = "%#{search_keyword}%"
    sessions.where("location LIKE :pattern OR description LIKE :pattern", pattern: pattern)
  end

  def search_keyword
    params[:keyword].to_s.strip
  end

  def location_filter
    params[:location].to_s.strip
  end

  def start_date_filter
    Date.parse(params[:start_date].to_s)
  rescue Date::Error
    nil
  end

  def end_date_filter
    Date.parse(params[:end_date].to_s)
  rescue Date::Error
    nil
  end

  def month_filter
    Date.strptime("#{params[:month]}-01", "%Y-%m-%d")
  rescue Date::Error
    nil
  end

  def weekday_filter
    Integer(params[:weekday], exception: false)&.then { |value| value if value.between?(0, 6) }
  end

  def minimum_capacity
    Integer(params[:minimum_capacity], exception: false)&.then { |value| value if value.positive? }
  end
end
