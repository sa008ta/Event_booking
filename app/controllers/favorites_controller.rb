class FavoritesController < ApplicationController
  before_action :require_login

  def index
    @event_favorites = current_user.favorites.where(favoritable_type: "Event").includes(:favoritable)
    @event_session_favorites = current_user.favorites
      .where(favoritable_type: "EventSession")
      .includes(favoritable: :event)
  end

  def create
    favoritable = favorite_scope.find(params[:favoritable_id])
    current_user.favorites.find_or_create_by!(favoritable: favoritable)
    redirect_back fallback_location: home_path
  end

  def destroy
    current_user.favorites.find(params[:id]).destroy!
    redirect_back fallback_location: favorites_path
  end

  private

  def favorite_scope
    case params[:favoritable_type]
    when "Event"
      Event.all
    when "EventSession"
      EventSession.all
    else
      raise ActiveRecord::RecordNotFound
    end
  end
end
