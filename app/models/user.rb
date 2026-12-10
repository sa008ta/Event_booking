class User < ApplicationRecord
  VERIFICATION_CODE_EXPIRY = 15.minutes

  attr_accessor :requires_email_verification

  has_secure_password

  before_create :mark_existing_accounts_verified

  has_many :reservations, dependent: :destroy
  has_many :personal_schedules, dependent: :destroy
  has_many :favorites, dependent: :destroy

  normalizes :student_num, with: ->(value) { value.strip }
  normalizes :email, with: ->(value) { value.strip.downcase }

  validates :student_num, presence: { message: "学籍番号を入力してください" },
    uniqueness: { message: "この学籍番号は使われています" }
  validates :name, presence: { message: "名前を入力してください" }
  validates :email, presence: { message: "メールアドレスを入力してください" },
    uniqueness: { message: "このメールアドレスは使われています" },
    format: { with: URI::MailTo::EMAIL_REGEXP, message: "正しいメールアドレス形式で入力してください", allow_blank: true }
  validates :password, length: { minimum: 8, message: "パスワードは8文字以上で入力してください" }, if: -> { password.present? }
  validates :password_confirmation, presence: { message: "パスワード確認を入力してください" }, if: -> { password.present? }

  def email_verified?
    email_verified_at.present?
  end

  def issue_verification_code!
    code = SecureRandom.random_number(1_000_000).to_s.rjust(6, "0")
    update!(
      email_verified_at: nil,
      verification_code_digest: BCrypt::Password.create(code),
      verification_code_sent_at: Time.current,
      verification_attempts: 0
    )
    code
  end

  def verify_email(code)
    if verification_code_digest.blank? ||
        verification_code_expired? ||
        verification_attempts >= 5
      return false
    end

    verified = BCrypt::Password.new(verification_code_digest).is_password?(code.to_s)
    unless verified
      increment!(:verification_attempts)
      return false
    end

    update(
      email_verified_at: Time.current,
      verification_code_digest: nil,
      verification_code_sent_at: nil,
      verification_attempts: 0
    )
  rescue BCrypt::Errors::InvalidHash
    false
  end

  private

  def mark_existing_accounts_verified
    self.email_verified_at ||= Time.current unless requires_email_verification
  end

  def verification_code_expired?
    verification_code_sent_at.blank? ||
      verification_code_sent_at < VERIFICATION_CODE_EXPIRY.ago
  end
end
