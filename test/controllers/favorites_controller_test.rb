require "test_helper"

class FavoritesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      student_num: "JS2530",
      name: "お気に入り太郎",
      email: "favorite@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    post login_url,
      params: {
        session: {
          identifier: @user.student_num,
          password: "password123"
        }
      }
  end

  test "event and event session can be favorited" do
    event = events(:job_fair)
    event_session = event_sessions(:job_fair_tokyo)

    assert_difference "Favorite.count", 2 do
      post favorites_url, params: { favoritable_type: "Event", favoritable_id: event.id }
      post favorites_url, params: { favoritable_type: "EventSession", favoritable_id: event_session.id }
    end

    assert_redirected_to home_path
    assert Favorite.exists?(user: @user, favoritable: event)
    assert Favorite.exists?(user: @user, favoritable: event_session)
  end

  test "favorite registration is idempotent" do
    event = events(:job_fair)

    assert_difference "Favorite.count", 1 do
      2.times do
        post favorites_url, params: { favoritable_type: "Event", favoritable_id: event.id }
      end
    end
  end

  test "favorite creation replaces only the favorite button with turbo" do
    event = events(:job_fair)

    post favorites_url,
      params: { favoritable_type: "Event", favoritable_id: event.id },
      headers: { "ACCEPT" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_includes response.media_type, "turbo-stream"
    assert_includes response.body, "turbo-stream action=\"replace\""
    assert_includes response.body, "favorite_event_#{event.id}"
  end

  test "favorite list separates events and sessions" do
    event_favorite = Favorite.create!(user: @user, favoritable: events(:job_fair))
    session_favorite = Favorite.create!(user: @user, favoritable: event_sessions(:job_fair_tokyo))

    get favorites_url

    assert_response :success
    assert_select "article[data-favorite-id='#{event_favorite.id}']", text: /就職説明会/
    assert_select "article[data-favorite-id='#{session_favorite.id}']", text: /東京ドーム/
  end

  test "favorite can be removed" do
    favorite = Favorite.create!(user: @user, favoritable: events(:job_fair))

    assert_difference "Favorite.count", -1 do
      delete favorite_url(id: favorite.id)
    end

    assert_redirected_to favorites_path
  end

  test "favorite removal from list removes only its card with turbo" do
    favorite = Favorite.create!(user: @user, favoritable: events(:job_fair))

    delete favorite_url(id: favorite.id),
      params: { remove_from_list: true },
      headers: { "ACCEPT" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_includes response.body, "favorite_card_#{favorite.id}"
    assert_includes response.body, "turbo-stream action=\"remove\""
  end

  test "another user's favorite cannot be removed" do
    other_user = User.create!(
      student_num: "JS2531",
      name: "別利用者",
      email: "other-favorite@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    favorite = Favorite.create!(user: other_user, favoritable: events(:job_fair))

    assert_no_difference "Favorite.count" do
      delete favorite_url(id: favorite.id)
    end
    assert_response :not_found
  end
end
