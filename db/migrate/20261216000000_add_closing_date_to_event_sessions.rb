class AddClosingDateToEventSessions < ActiveRecord::Migration[8.1]
  def up
    add_column :event_sessions, :closing_date, :datetime, null: true

    EventSession.reset_column_information
    EventSession.find_each do |event_session|
      event_session.update_column(:closing_date, event_session.start_at - 7.days)
    end

    change_column_null :event_sessions, :closing_date, false
    add_index :event_sessions, :closing_date
  end

  def down
    remove_index :event_sessions, :closing_date
    remove_column :event_sessions, :closing_date
  end
end
