class CreateBrandOffers < ActiveRecord::Migration[8.1]
  def change
    create_table :brand_offers do |t|
      t.references :brand, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.integer :points_required, default: 0
      t.integer :category_ids, array: true, default: []
      t.boolean :active, default: true
      t.timestamps
    end
  end
end
