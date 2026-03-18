class CreateQuizzes < ActiveRecord::Migration[8.1]
  def change
    create_table :quizzes do |t|
      t.references :quizzable, polymorphic: true, null: false
      t.text :question, null: false
      t.jsonb :options, null: false, default: []
      t.string :correct_answer, null: false
      t.integer :points_value, default: 10
      t.timestamps
    end
  end
end
