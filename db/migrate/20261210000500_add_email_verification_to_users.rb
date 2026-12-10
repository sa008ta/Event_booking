class AddEmailVerificationToUsers < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :email_verified_at, :datetime
    add_column :users, :verification_code_digest, :string
    add_column :users, :verification_code_sent_at, :datetime
    add_column :users, :verification_attempts, :integer, null: false, default: 0

    execute "UPDATE users SET email_verified_at = CURRENT_TIMESTAMP"
  end

  def down
    remove_columns(
      :users,
      :email_verified_at,
      :verification_code_digest,
      :verification_code_sent_at,
      :verification_attempts
    )
  end
end
