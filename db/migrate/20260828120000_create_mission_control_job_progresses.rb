class CreateMissionControlJobProgresses < ActiveRecord::Migration[7.1]
  def change
    create_table :mission_control_job_progresses do |t|
      t.string :job_id, null: false
      t.integer :current, default: 0, null: false
      t.integer :total
      t.integer :percent
      t.string :message
      t.boolean :stop_requested, default: false, null: false

      t.timestamps
    end

    add_index :mission_control_job_progresses, :job_id, unique: true
  end
end
