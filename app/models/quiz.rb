class Quiz < ApplicationRecord
  belongs_to :quizzable, polymorphic: true
  has_many :quiz_answers, dependent: :destroy

  validates :question, :correct_answer, presence: true
  validates :options, presence: true

  def answered_by?(user)
    quiz_answers.exists?(user: user)
  end

  def answer_for(user)
    quiz_answers.find_by(user: user)
  end
end
