class CreateGoals < ActiveRecord::Migration[8.1]
  def change
    create_table :goals do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.integer :goal_type, default: 0, null: false
      t.integer :term, default: 0, null: false
      t.integer :status, default: 0, null: false
      t.integer :source, default: 0, null: false
      t.references :category, null: true, foreign_key: true
      t.integer :time_available
      t.integer :mood, default: 4
      t.integer :total_points, default: 0
      t.decimal :progress_percentage, precision: 5, scale: 2, default: 0.0
      t.date :target_date
      t.boolean :ai_generated_steps, default: false
      t.timestamps
    end
    add_index :goals, [ :user_id, :status ]
    add_index :goals, [ :user_id, :term ]
  end
end
