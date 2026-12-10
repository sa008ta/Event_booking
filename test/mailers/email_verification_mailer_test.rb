require "test_helper"

class EmailVerificationMailerTest < ActionMailer::TestCase
  test "verification email contains six digit code" do
    user = User.create!(
      student_num: "JS2542",
      name: "認証太郎",
      email: "verify@example.com",
      password: "password123",
      password_confirmation: "password123"
    )

    email = EmailVerificationMailer.with(user: user, code: "012345").verification_code

    assert_equal [ "verify@example.com" ], email.to
    assert_equal [ "no-reply@example.com" ], email.from
    assert_includes email.html_part.body.to_s, "012345"
    assert_includes email.text_part.body.to_s, "15分間有効"
  end
end
