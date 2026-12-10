class EventSessionsController < ApplicationController
  before_action :require_login

  def index
    @event = Event
      .includes(event_sessions: :reservations)
      .find_by!(event_id: params[:event_id])
  end
end
