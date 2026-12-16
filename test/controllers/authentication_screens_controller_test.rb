require "test_helper"

class AuthenticationScreensControllerTest < ActionDispatch::IntegrationTest
  setup do
    @attributes = {
      student_num: "JS2500", name: "山田太郎", email: "student@example.com",
      password: "password123", password_confirmation: "password123"
    }
  end

  test "login screen displays the requested fields and registration link" do
    get root_url

    assert_response :success
    assert_select "input[name='session[identifier]']"
    assert_select "input[name='session[password]'][type='password']"
    assert_select "input[type='submit']:not([disabled])"
    assert_select "a[href=?]", sign_up_path
    assert_select ".app-header", count: 0
    assert_select ".app-footer", count: 0
  end

  test "registration screen displays the requested fields and login link" do
    get sign_up_url

    assert_response :success
    assert_select "input[name='user[student_num]']"
    assert_select "input[name='user[name]']"
    assert_select "input[name='user[email]'][type='email']"
    assert_select "input[name='user[password]'][type='password'][minlength='8']"
    assert_select "input[name='user[password_confirmation]'][type='password']"
    assert_select "input[type='submit']:not([disabled])"
    assert_select "a[href=?]", login_path
    assert_select "a[href=?]", verification_path, count: 0
  end

  test "registration stores a hashed password and sends verification code" do
    assert_difference [ "User.count", "ActionMailer::Base.deliveries.size" ], 1 do
      post sign_up_url, params: { user: @attributes }
    end

    user = User.last
    assert_not_equal @attributes[:password], user.password_digest
    assert user.authenticate(@attributes[:password])
    assert_not user.email_verified?
    assert_redirected_to verification_path
    follow_redirect!
    assert_response :success
    assert_select "input[name='verification[code]']"
    assert_select "form[action=?]", resend_verification_path
    assert_match(/\d{6}/, ActionMailer::Base.deliveries.last.text_part.body.to_s)
  end

  test "verification code completes login" do
    post sign_up_url, params: { user: @attributes }
    user = User.last
    code = user.issue_verification_code!

    post verification_url, params: { verification: { code: code } }

    assert_redirected_to home_path
    assert user.reload.email_verified?
  end

  test "wrong verification code is rejected and limited to five attempts" do
    post sign_up_url, params: { user: @attributes }
    user = User.last
    user.issue_verification_code!

    5.times do
      post verification_url, params: { verification: { code: "000000" } }
      assert_response :unprocessable_entity
    end
    assert_equal 5, user.reload.verification_attempts
  end

  test "unverified user is sent to verification after correct login" do
    user = User.create!(@attributes.merge(email_verified_at: nil))
    user.issue_verification_code!

    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    assert_redirected_to verification_path
  end

  test "event list totals remaining capacity across sessions" do
    user = User.create!(@attributes)
    Reservation.create!(user: user, event_session: event_sessions(:job_fair_tokyo))
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    get home_url

    assert_select "article[data-event-id='job_fair']", text: /残席.*94人 \/ 95人/m
  end

  test "event list filters by keyword location date range month weekday and capacity" do
    User.create!(@attributes)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    get home_url,
      params: {
        keyword: "就職",
        location: "大阪",
        start_date: "2027-01-20",
        end_date: "2027-01-31",
        month: "2027-01",
        weekdays: [ 0, 6 ]
      }

    assert_response :success
    assert_select "article[data-event-id]", count: 1
    assert_select "article[data-event-id='job_fair']"
  end

  test "event list shows no results for unmatched filters" do
    User.create!(@attributes)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    get home_url, params: { keyword: "存在しないイベント" }

    assert_response :success
    assert_select "[role=status]", text: "該当するイベントが見つかりませんでした"
  end

  test "event list can be sorted by name" do
    User.create!(@attributes)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    get home_url, params: { sort: "name" }

    assert_select "article[data-event-id] h4" do |headings|
      assert_equal %w[キャリアセミナー 学校説明会 就職説明会], headings.map(&:text)
    end
  end

  test "invalid registration shows errors without creating a user" do
    User.create!(@attributes)
    assert_no_difference "User.count" do
      post sign_up_url, params: { user: @attributes.merge(password: "short", password_confirmation: "short") }
    end

    assert_response :unprocessable_entity
    assert_select "[role=alert]", text: /この学籍番号は使われています/
    assert_select "[role=alert]", text: /このメールアドレスは使われています/
    assert_select "[role=alert]", text: /パスワードは8文字以上で入力してください/
  end

  test "registration rejects missing or mismatched confirmation" do
    [ nil, "another-password" ].each do |confirmation|
      assert_no_difference "User.count" do
        post sign_up_url, params: { user: @attributes.merge(password_confirmation: confirmation) }
      end
      assert_response :unprocessable_entity
    end
  end

  test "login accepts a student number or email" do
    User.create!(@attributes)
    [ "JS2500", "STUDENT@example.com" ].each do |identifier|
      reset!
      post login_url, params: { session: { identifier: identifier, password: @attributes[:password] } }
      assert_redirected_to home_path
      follow_redirect!
      assert_response :success
      assert_select "article[data-event-id]", count: 3
    end
  end

  test "login rejects wrong credentials" do
    User.create!(@attributes)
    [ "JS2500", "unknown" ].each do |identifier|
      post login_url, params: { session: { identifier: identifier, password: "wrong" } }
      assert_response :unprocessable_entity
      assert_select "[role=alert]", text: "メールアドレス・学籍番号かパスワードが違います"
    end
  end

  test "home requires a logged in user" do
    get home_url

    assert_redirected_to login_path
  end

  test "logged in user cannot open login or registration screens" do
    User.create!(@attributes)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    [ root_url, login_url, sign_up_url ].each do |url|
      get url
      assert_redirected_to home_path
    end
  end

  test "logged in user cannot register or log in again" do
    User.create!(@attributes)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    assert_no_difference "User.count" do
      post sign_up_url,
        params: {
          user: @attributes.merge(
            student_num: "JS2503",
            email: "another@example.com"
          )
        }
    end
    assert_redirected_to home_path

    post login_url, params: { session: { identifier: "unknown", password: "wrong" } }
    assert_redirected_to home_path
  end

  test "event list links each event to its sessions" do
    User.create!(@attributes)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    get home_url

    assert_select "a[href=?]", event_sessions_path(event_id: "job_fair"), text: "開催回を見る"
  end

  test "session list shows every session and remaining capacity" do
    user = User.create!(@attributes)
    event_session = event_sessions(:job_fair_tokyo)
    Reservation.create!(user: user, event_session: event_session)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    get event_sessions_url(event_id: "job_fair")

    assert_response :success
    assert_select "h2", "就職説明会"
    assert_select "article[data-event-session-id]", count: 2
    assert_select "article[data-event-session-id]", text: /募集締め切り.*2027年01月16日 23:59/m
    assert_select "article[data-event-session-id] button.favorite-button:not([disabled])",
      count: 2,
      text: "☆"
    assert_select "article[data-event-session-id='#{event_session.id}']", text: /受付中.*東京ドーム.*45人.*44人/m
    assert_select "a[href=?]", home_path, text: "イベント一覧へ戻る"
  end

  test "session list shows full sessions" do
    user = User.create!(@attributes)
    event_session = event_sessions(:job_fair_tokyo)
    event_session.update!(capacity: 1)
    Reservation.create!(user: user, event_session: event_session)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    get event_sessions_url(event_id: "job_fair")

    assert_select "article[data-event-session-id='#{event_session.id}']", text: /満席.*0人/m
  end

  test "session list closes booking after the deadline" do
    User.create!(@attributes)
    event_session = event_sessions(:job_fair_tokyo)
    event_session.update!(closing_date: 1.minute.ago)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    get event_sessions_url(event_id: "job_fair")

    assert_select "article[data-event-session-id='#{event_session.id}']", text: /受付終了/
    assert_select "article[data-event-session-id='#{event_session.id}'] button[disabled]",
      text: "受付終了"
  end

  test "session list filters only matching sessions" do
    User.create!(@attributes)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    get event_sessions_url(event_id: "job_fair"),
      params: {
        location: "大阪",
        start_date: "2027-01-20",
        end_date: "2027-01-31",
        month: "2027-01",
        weekdays: [ 0, 6 ]
      }

    assert_response :success
    assert_select "article[data-event-session-id]", count: 1
    assert_select "article[data-event-session-id='#{event_sessions(:job_fair_osaka).id}']"
  end

  test "session list shows no results for unmatched filters" do
    User.create!(@attributes)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    get event_sessions_url(event_id: "job_fair"), params: { location: "存在しない場所" }

    assert_response :success
    assert_select "[role=status]", text: "該当する開催回が見つかりませんでした"
  end

  test "session list can be sorted latest first" do
    User.create!(@attributes)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    get event_sessions_url(event_id: "job_fair"), params: { sort: "latest" }

    assert_select "article[data-event-session-id]" do |articles|
      assert_equal event_sessions(:job_fair_osaka).id.to_s,
        articles.first["data-event-session-id"]
    end
  end

  test "session list requires a logged in user" do
    get event_sessions_url(event_id: "job_fair")

    assert_redirected_to login_path
  end

  test "footer destinations require login and render their screens" do
    User.create!(@attributes)
    post login_url, params: { session: { identifier: "JS2500", password: @attributes[:password] } }

    get calendar_url
    assert_response :success
    assert_select "h2", /\d{4}年\d{2}月/
    assert_select ".app-footer"

    get mypage_url
    assert_response :success
    assert_select "h2", "マイページ"
    assert_select ".app-footer"
  end
end
