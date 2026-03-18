class CreateBrands < ActiveRecord::Migration[8.1]
  def change
    create_table :brands do |t|
      t.string :name
      t.string :logo
      t.text :description
      t.string :website

      t.timestamps
    end
  end
end
