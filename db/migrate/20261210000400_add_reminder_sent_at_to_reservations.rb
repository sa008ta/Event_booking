class AddReminderSentAtToReservations < ActiveRecord::Migration[8.1]
  def change
    add_column :reservations, :reminder_sent_at, :datetime
    add_index :reservations, :reminder_sent_at
  end
end
