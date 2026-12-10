class EventSessionsController < ApplicationController
  before_action :require_login

  def index
    @event = Event
      .includes(:event_sessions)
      .find_by!(event_id: params[:event_id])
    @event_sessions = filtered_sessions.includes(:reservations)
  end

  private

  def filtered_sessions
    sessions = @event.event_sessions
    sessions = sessions.where("location LIKE ?", "%#{location_filter}%") if location_filter.present?
    sessions = sessions.where(start_at: date_filter.beginning_of_day...(date_filter + 1.day).beginning_of_day) if date_filter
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

  def date_filter
    Date.parse(params[:date].to_s)
  rescue Date::Error
    nil
  end

  def minimum_capacity
    Integer(params[:minimum_capacity], exception: false)&.then { |value| value if value.positive? }
  end
end
