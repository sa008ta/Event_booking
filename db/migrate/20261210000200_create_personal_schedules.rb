class CreatePersonalSchedules < ActiveRecord::Migration[8.1]
  def change
    create_table :personal_schedules do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.datetime :start_at, null: false
      t.text :memo

      t.timestamps
    end

    add_index :personal_schedules, %i[user_id start_at]
  end
end
