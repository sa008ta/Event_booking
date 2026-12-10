require "test_helper"

class MypagesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      student_num: "JS2510",
      name: "山田花子",
      email: "hanako@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  test "mypage shows account menus without profile details" do
    login

    get mypage_url

    assert_response :success
    assert_select "h2", "マイページ"
    assert_select ".profile-summary", count: 0
    assert_select "a[href=?]", account_path
    assert_select "a[href=?]", my_reservations_path
    assert_select "a[href=?]", favorites_path, text: /お気に入り/
    assert_select "form[action=?]", logout_path
  end

  test "account information is read only until edit is selected" do
    login

    get account_url

    assert_response :success
    assert_select ".account-summary", text: /JS2510.*山田花子.*hanako@example.com/m
    assert_select "input:not([type=hidden])", count: 0
    assert_select "a[href=?]", edit_account_path, text: "編集する"

    get edit_account_url

    assert_response :success
    assert_select "input[name='user[name]']"
    assert_select "input[name='user[email]']"
  end

  test "account can be updated without changing password" do
    login

    patch account_url,
      params: { user: { name: "更新花子", email: "updated@example.com" } }

    assert_redirected_to account_path
    @user.reload
    assert_equal "更新花子", @user.name
    assert_equal "updated@example.com", @user.email
    assert @user.authenticate("password123")
  end

  test "invalid account email is shown as an error" do
    login

    patch account_url, params: { user: { name: @user.name, email: "invalid" } }

    assert_response :unprocessable_entity
    assert_select "[role=alert]", text: /正しいメールアドレス形式/
  end

  test "account password can be changed" do
    login

    patch account_url,
      params: {
        user: {
          password: "newpassword123",
          password_confirmation: "newpassword123"
        }
      }

    assert_redirected_to account_path
    assert @user.reload.authenticate("newpassword123")
  end

  test "logout ends the login session" do
    login

    delete logout_url

    assert_redirected_to login_path
    get mypage_url
    assert_redirected_to login_path
  end

  test "account deletion removes user and reservations" do
    login
    Reservation.create!(user: @user, event_session: event_sessions(:job_fair_tokyo))

    assert_difference [ "User.count", "Reservation.count" ], -1 do
      delete account_url
    end

    assert_redirected_to login_path
  end

  test "account deletion requires an in-app confirmation" do
    login

    get confirm_account_deletion_url

    assert_response :success
    assert_select "h1", "アカウントを削除します"
    assert_select ".confirmation-actions a", text: "いいえ"
    assert_select ".confirmation-actions form[action=?]", account_path
    assert_select ".confirmation-actions button", text: "はい、削除します"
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
