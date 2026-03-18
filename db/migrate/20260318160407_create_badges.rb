class CreateBadges < ActiveRecord::Migration[8.1]
  def change
    create_table :badges do |t|
      t.string :name
      t.text :description
      t.string :icon
      t.string :condition_type
      t.integer :condition_value

      t.timestamps
    end
  end
end
