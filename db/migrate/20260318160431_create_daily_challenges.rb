class CreateDailyChallenges < ActiveRecord::Migration[8.1]
  def change
    create_table :daily_challenges do |t|
      t.string :title
      t.text :description
      t.references :category, null: false, foreign_key: true
      t.integer :difficulty
      t.integer :points_value
      t.date :challenge_date

      t.timestamps
    end
  end
end
