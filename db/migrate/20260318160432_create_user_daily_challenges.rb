class CreateUserDailyChallenges < ActiveRecord::Migration[8.1]
  def change
    create_table :user_daily_challenges do |t|
      t.references :user, null: false, foreign_key: true
      t.references :daily_challenge, null: false, foreign_key: true
      t.integer :status, default: 0, null: false
      t.datetime :completed_at
      t.timestamps
    end
    add_index :user_daily_challenges, [ :user_id, :daily_challenge_id ], unique: true
  end
end
