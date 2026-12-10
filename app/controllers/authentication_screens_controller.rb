class AuthenticationScreensController < ApplicationController
  before_action :redirect_authenticated_user,
    only: %i[login sign_up create_user create_session]
  before_action :require_login, only: :home

  def login
  end

  def sign_up
    @user = User.new
  end

  def create_user
    @user = User.new(user_params)
    if @user.save
      reset_session
      session[:user_id] = @user.id
      redirect_to home_path
    else
      render :sign_up, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    raise if @user.valid?

    render :sign_up, status: :unprocessable_entity
  end

  def create_session
    identifier = params.dig(:session, :identifier).to_s.strip
    password = params.dig(:session, :password).to_s
    user = User.find_by(student_num: identifier)
    user ||= User.find_by(email: identifier.downcase)

    if user&.authenticate(password)
      reset_session
      session[:user_id] = user.id
      redirect_to home_path
    else
      @login_error = "メールアドレス・学籍番号かパスワードが違います"
      render :login, status: :unprocessable_entity
    end

    def destroy_session
      reset_session
      redirect_to login_path, notice: "ログアウトしました"
    end
  end

  def verification
  end

  def home
    events = Event.includes(event_sessions: :reservations)
    sessions = filter_sessions(EventSession.all)
    @events = events.joins(:event_sessions)
      .where(event_sessions: { id: sessions.select(:id) })
      .distinct
    @events = sort_events(@events)
  end

  private

  def sort_events(events)
    case params[:sort]
    when "name"
      events.order(:name)
    when "start_at"
      events.to_a.sort_by { |event| event.event_sessions.map(&:start_at).min }
    when "remaining_capacity"
      events.to_a.sort_by { |event| -event.total_remaining_capacity }
    when "oldest"
      events.order(:created_at)
    else
      events.order(created_at: :desc)
    end
  end

  def filter_sessions(sessions)
    sessions = sessions.where("event_sessions.location LIKE ?", "%#{location_filter}%") if location_filter.present?
    sessions = sessions.where("event_sessions.start_at >= ?", start_date_filter.beginning_of_day) if start_date_filter
    sessions = sessions.where("event_sessions.start_at < ?", (end_date_filter + 1.day).beginning_of_day) if end_date_filter
    sessions = sessions.where(
      "event_sessions.start_at >= ? AND event_sessions.start_at < ?",
      month_filter.beginning_of_month,
      month_filter.next_month.beginning_of_month
    ) if month_filter
    sessions = sessions.where("DAYOFWEEK(event_sessions.start_at) = ?", weekday_filter + 1) if weekday_filter
    sessions = sessions.where("event_sessions.capacity >= ?", minimum_capacity) if minimum_capacity
    return sessions if search_keyword.blank?

    pattern = "%#{search_keyword}%"
    sessions.joins(:event)
      .where(
        "events.name LIKE :pattern OR events.description LIKE :pattern OR " \
          "event_sessions.location LIKE :pattern OR event_sessions.description LIKE :pattern",
        pattern: pattern
      )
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

  def redirect_authenticated_user
    redirect_to home_path if current_user
  end

  def user_params
    params.require(:user).permit(:student_num, :name, :email, :password, :password_confirmation)
  end
end
