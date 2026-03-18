class CreateQuizAnswers < ActiveRecord::Migration[8.1]
  def change
    create_table :quiz_answers do |t|
      t.references :user, null: false, foreign_key: true
      t.references :quiz, null: false, foreign_key: true
      t.string :answer
      t.boolean :correct, default: false
      t.timestamps
    end
    add_index :quiz_answers, [ :user_id, :quiz_id ], unique: true
  end
end
