class QuizAnswersController < ApplicationController
  before_action :set_goal
  before_action :set_quiz

  def create
    if @quiz.answered_by?(current_user)
      return render json: { error: "Déjà répondu" }, status: :unprocessable_entity
    end

    correct = params[:answer].to_s.upcase == @quiz.correct_answer.to_s.upcase
    @answer = QuizAnswer.create!(
      user: current_user,
      quiz: @quiz,
      answer: params[:answer],
      correct: correct
    )

    points = correct ? PointsService.award_for_quiz_correct(current_user, @quiz) : 0

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("quiz-#{@quiz.id}", partial: "quizzes/quiz_result", locals: { quiz: @quiz, answer: @answer, points: points }),
          turbo_stream.replace("points-display", partial: "shared/points_badge", locals: { user_points: current_user.user_points.reload })
        ]
      end
      format.json { render json: { correct: correct, points: points } }
    end
  end

  private

  def set_goal
    @goal = current_user.goals.find(params[:goal_id])
  end

  def set_quiz
    @quiz = @goal.quizzes.find(params[:quiz_id])
  end
end
