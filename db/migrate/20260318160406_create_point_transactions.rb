class CreatePointTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :point_transactions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :pointable, polymorphic: true, null: false
      t.integer :points
      t.string :reason

      t.timestamps
    end
  end
end
