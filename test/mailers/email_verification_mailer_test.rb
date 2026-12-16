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
    assert_includes email.subject, "15分間有効"
    assert_includes email.html_part.body.to_s, "012345"
    assert_includes email.text_part.body.to_s, "認証コードの有効期限は15分です"
  end
end
