class AccountsController < ApplicationController
  before_action :require_login

  def show
    @user = current_user
  end

  def edit
    @user = current_user
  end

  def update
    @user = current_user

    if @user.update(account_params)
      redirect_to account_path, notice: "アカウント情報を更新しました"
    else
      render :edit, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    @user.valid?
    render :edit, status: :unprocessable_entity
  end

  def confirm_destroy
    @user = current_user
  end

  def destroy
    current_user.destroy!
    reset_session
    redirect_to login_path, notice: "アカウントを削除しました"
  end

  private

  def account_params
    params.require(:user)
      .permit(:name, :email, :password, :password_confirmation)
      .tap do |permitted|
        if permitted[:password].blank?
          permitted.delete(:password)
          permitted.delete(:password_confirmation)
        end
      end
  end
end
