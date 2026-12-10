class CreateEventsAndEventSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.string :event_id, null: false
      t.string :name, null: false
      t.text :description

      t.timestamps
    end

    add_index :events, :event_id, unique: true

    create_table :event_sessions do |t|
      t.references :event, null: false, foreign_key: true
      t.datetime :start_at, null: false
      t.integer :capacity, null: false
      t.string :location, null: false
      t.text :description

      t.timestamps
    end

    add_index :event_sessions, %i[event_id start_at]

    create_table :reservations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :event_session, null: false, foreign_key: true

      t.timestamps
    end

    add_index :reservations, %i[user_id event_session_id], unique: true
  end
end
