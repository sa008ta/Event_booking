class EmailVerificationMailer < ApplicationMailer
  def verification_code
    @user = params.fetch(:user)
    @code = params.fetch(:code)

    mail(
      to: @user.email,
      subject: "【Event Booking】メール認証コード（15分間有効）"
    )
  end
end
