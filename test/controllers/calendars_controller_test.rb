require "test_helper"

class CalendarsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      student_num: "JS2520",
      name: "予定太郎",
      email: "schedule@example.com",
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

  test "calendar displays reservations and personal schedules" do
    Reservation.create!(user: @user, event_session: event_sessions(:job_fair_tokyo))
    PersonalSchedule.create!(user: @user, title: "企業研究", start_at: "2027-01-23 15:00")

    get calendar_url(month: "2027-01")

    assert_response :success
    assert_select "h2", "2027年01月"
    assert_select "a[aria-label='前月']", text: "‹"
    assert_select "a[aria-label='翌月']", text: "›"
    assert_select ".calendar-day--saturday .calendar-date", minimum: 4
    assert_select ".calendar-day--sunday .calendar-date", minimum: 4
    assert_select "a[href=?]", schedule_path(date: "2027-01-23")
    assert_select ".calendar-item--reservation", text: "就職説明会"
    assert_select ".calendar-item", text: "企業研究"
  end

  test "schedule day shows reservation and personal schedules" do
    Reservation.create!(user: @user, event_session: event_sessions(:job_fair_tokyo))
    PersonalSchedule.create!(user: @user, title: "面談", start_at: "2027-01-23 15:00")

    get schedule_url(date: "2027-01-23")

    assert_response :success
    assert_select ".day-item--reservation", text: /就職説明会/
    assert_select ".day-item", text: /面談/
  end

  test "personal schedule can be created updated and deleted" do
    post schedules_url(date: "2027-01-23"),
      params: {
        personal_schedule: {
          title: "模擬面接",
          start_at: "2027-01-23T16:00",
          memo: "資料を準備"
        }
      }

    schedule = PersonalSchedule.last
    assert_redirected_to schedule_path(date: "2027-01-23")
    assert_equal @user, schedule.user

    patch personal_schedule_url(date: "2027-01-23", id: schedule.id),
      params: { personal_schedule: { title: "面接練習" } }
    assert_redirected_to schedule_path(date: "2027-01-23")
    assert_equal "面接練習", schedule.reload.title

    get schedule_url(date: "2027-01-23", edit: schedule.id)
    assert_response :success
    assert_select "input[name='personal_schedule[title]'][value='面接練習']"

    assert_difference "PersonalSchedule.count", -1 do
      delete personal_schedule_url(date: "2027-01-23", id: schedule.id)
    end
  end

  test "personal schedule title is required" do
    assert_no_difference "PersonalSchedule.count" do
      post schedules_url(date: "2027-01-23"),
        params: {
          personal_schedule: {
            title: "",
            start_at: "2027-01-23T16:00"
          }
        }
    end

    assert_response :unprocessable_entity
    assert_select "[role=alert]", text: /タイトルを入力してください/
  end
end
