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
    @favorite = current_user.favorites.find_or_create_by!(favoritable: favoritable)

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_back fallback_location: home_path }
    end
  end

  def destroy
    favorite = current_user.favorites.find(params[:id])
    @favoritable = favorite.favoritable
    @favorite_card_id = "favorite_card_#{favorite.id}"
    @remove_from_list = params[:remove_from_list] == "true"
    favorite.destroy!

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_back fallback_location: favorites_path }
    end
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
