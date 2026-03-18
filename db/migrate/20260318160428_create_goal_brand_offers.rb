class CreateGoalBrandOffers < ActiveRecord::Migration[8.1]
  def change
    create_table :goal_brand_offers do |t|
      t.references :goal, null: false, foreign_key: true
      t.references :brand_offer, null: false, foreign_key: true
      t.bigint :step_id
      t.timestamps
    end
    add_index :goal_brand_offers, [ :goal_id, :brand_offer_id ], unique: true
  end
end
