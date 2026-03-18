class AddCategoryIdsToBrandOffers < ActiveRecord::Migration[8.1]
  def change
    add_column :brand_offers, :category_ids, :integer, array: true, default: []
  end
end
