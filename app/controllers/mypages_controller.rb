class MypagesController < ApplicationController
  before_action :require_login

  def show
    @reservation_count = current_user.reservations.count
  end
end
