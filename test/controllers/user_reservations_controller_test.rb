require "test_helper"

class UserReservationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      student_num: "JS2511",
      name: "予約花子",
      email: "booking@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    @event_session = event_sessions(:job_fair_tokyo)
    post login_url,
      params: {
        session: {
          identifier: @user.student_num,
          password: "password123"
        }
      }
  end

  test "reservation list shows upcoming reservation" do
    reservation = Reservation.create!(user: @user, event_session: @event_session)

    get my_reservations_url

    assert_response :success
    assert_select "article[data-reservation-id='#{reservation.id}']", text: /予約確定.*就職説明会/m
    assert_select "form[action=?]", cancel_reservation_path(id: reservation.id)
    assert_select "select[name='sort']"
  end

  test "reservation list supports sorting by reservation date" do
    older = Reservation.create!(user: @user, event_session: event_sessions(:job_fair_tokyo))
    newer = Reservation.create!(user: @user, event_session: event_sessions(:job_fair_osaka))
    older.update_column(:created_at, 2.days.ago)
    newer.update_column(:created_at, 1.day.ago)

    get my_reservations_url, params: { sort: "reserved_newest" }

    assert_select "article[data-reservation-id]" do |articles|
      assert_equal newer.id.to_s, articles.first["data-reservation-id"]
    end
  end

  test "reservation can be cancelled" do
    reservation = Reservation.create!(user: @user, event_session: @event_session)

    assert_difference "Reservation.count", -1 do
      delete cancel_reservation_url(id: reservation.id)
    end

    assert_redirected_to my_reservations_path
  end

  test "another user's reservation cannot be cancelled" do
    other_user = User.create!(
      student_num: "JS2512",
      name: "別利用者",
      email: "other@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    reservation = Reservation.create!(user: other_user, event_session: @event_session)

    assert_no_difference "Reservation.count" do
      delete cancel_reservation_url(id: reservation.id)
    end
    assert_response :not_found
  end
end
