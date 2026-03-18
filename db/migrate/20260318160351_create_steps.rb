class CreateSteps < ActiveRecord::Migration[8.1]
  def change
    create_table :steps do |t|
      t.references :goal, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.integer :difficulty, default: 1, null: false
      t.integer :time_required
      t.integer :points_value, default: 0
      t.decimal :progress_weight, precision: 5, scale: 2, default: 1.0
      t.integer :position
      t.integer :status, default: 0, null: false
      t.integer :sort_mode, default: 0
      t.timestamps
    end
    add_index :steps, [ :goal_id, :position ]
    add_index :steps, [ :goal_id, :status ]
  end
end
