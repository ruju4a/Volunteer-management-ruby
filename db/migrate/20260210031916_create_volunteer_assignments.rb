class CreateVolunteerAssignments < ActiveRecord::Migration[8.1]
  def change
    create_table :volunteer_assignments do |t|
      t.references :volunteer, null: false, foreign_key: true
      t.references :event, null: false, foreign_key: true
      t.integer :assignment_status, null: false, default: 0
      t.float :hours_worked
      t.date :date_logged

      t.timestamps
    end
    add_index :volunteer_assignments, [:volunteer_id, :event_id], unique: true
  end
end
