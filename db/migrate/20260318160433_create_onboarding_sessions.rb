class CreateOnboardingSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :onboarding_sessions do |t|
      t.string :session_token, null: false
      t.text :raw_goal
      t.integer :step, default: 1, null: false
      t.boolean :completed, default: false
      t.jsonb :generated_steps, default: []
      t.jsonb :quiz_data, default: []
      t.integer :pending_points, default: 0
      t.timestamps
    end
    add_index :onboarding_sessions, :session_token, unique: true
  end
end
