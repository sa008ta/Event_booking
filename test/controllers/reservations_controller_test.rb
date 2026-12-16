require "test_helper"

class ReservationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      student_num: "JS2501",
      name: "予約太郎",
      email: "reservation@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    @event_session = event_sessions(:job_fair_tokyo)
  end

  test "reservation screen shows event and participant details" do
    login

    get new_reservation_url(event_session_id: @event_session.id)

    assert_response :success
    assert_select "h3", "就職説明会"
    assert_select "dl", text: /東京ドーム.*2027年01月16日 23:59.*45人/m
    assert_select "dl", text: /JS2501.*予約太郎.*reservation@example.com/m
    assert_select "input[type='submit']", count: 0
    assert_select "button[type='submit']", text: "予約を確定する"
  end

  test "reservation is created and returns to event list" do
    login

    assert_difference "Reservation.count", 1 do
      post reservation_url(event_session_id: @event_session.id)
    end

    assert_redirected_to home_path
    assert Reservation.exists?(user: @user, event_session: @event_session)
    follow_redirect!
    assert_select ".flash-message", text: "予約が完了しました"
  end

  test "duplicate reservation is rejected" do
    login
    Reservation.create!(user: @user, event_session: @event_session)

    assert_no_difference "Reservation.count" do
      post reservation_url(event_session_id: @event_session.id)
    end

    assert_response :unprocessable_entity
    assert_select "[role=alert]", text: "すでにこの開催回を予約しています"
  end

  test "full event session cannot be reserved" do
    login
    @event_session.update!(capacity: 1)
    Reservation.create!(
      user: User.create!(
        student_num: "JS2502",
        name: "先着太郎",
        email: "first@example.com",
        password: "password123",
        password_confirmation: "password123"
      ),
      event_session: @event_session
    )

    assert_no_difference "Reservation.count" do
      post reservation_url(event_session_id: @event_session.id)
    end

    assert_response :unprocessable_entity
    assert_select "[role=alert]", text: "満席のため予約できません"
  end

  test "closed event session cannot be reserved" do
    login
    @event_session.update!(closing_date: 1.minute.ago)

    assert_no_difference "Reservation.count" do
      post reservation_url(event_session_id: @event_session.id)
    end

    assert_response :unprocessable_entity
    assert_select "[role=alert]", text: "募集締め切り後のため予約できません"
    assert_select "button[disabled]", text: "予約を確定する"
  end

  test "reservation requires a logged in user" do
    get new_reservation_url(event_session_id: @event_session.id)

    assert_redirected_to login_path
  end

  private

  def login
    post login_url,
      params: {
        session: {
          identifier: @user.student_num,
          password: "password123"
        }
      }
  end
end
