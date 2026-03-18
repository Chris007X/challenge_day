class CreateSubSteps < ActiveRecord::Migration[8.1]
  def change
    create_table :sub_steps do |t|
      t.references :step, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.integer :difficulty, default: 1, null: false
      t.integer :time_required
      t.integer :points_value, default: 0
      t.decimal :progress_weight, precision: 5, scale: 2, default: 1.0
      t.integer :position
      t.integer :status, default: 0, null: false
      t.timestamps
    end
    add_index :sub_steps, [ :step_id, :position ]
  end
end
