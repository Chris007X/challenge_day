class CreateUserPoints < ActiveRecord::Migration[8.1]
  def change
    create_table :user_points do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.integer :total_points, default: 0, null: false
      t.integer :level, default: 1, null: false
      t.timestamps
    end
  end
end
