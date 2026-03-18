class DailyChallengesController < ApplicationController
  def index
    @challenges = DailyChallenge.for_today.includes(:category)
    @user_challenges = current_user.user_daily_challenges.index_by(&:daily_challenge_id)
  end

  def show
    @challenge = DailyChallenge.find(params[:id])
    @user_challenge = current_user.user_daily_challenges.find_or_initialize_by(daily_challenge: @challenge)
  end

  def random
    @challenge = DailyChallenge.for_today.order(Arel.sql("RANDOM()")).first
    if @challenge
      redirect_to @challenge
    else
      redirect_to daily_challenges_path, notice: "Aucun défi disponible aujourd'hui."
    end
  end

  def complete
    @challenge = DailyChallenge.find(params[:id])
    @user_challenge = current_user.user_daily_challenges.find_or_initialize_by(daily_challenge: @challenge)

    if @user_challenge.new_record? || @user_challenge.pending?
      @user_challenge.update!(status: :completed, completed_at: Time.current)
      points = PointsService.award_for_daily_challenge(current_user, @challenge)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace("challenge-#{@challenge.id}", partial: "daily_challenges/challenge_card", locals: { challenge: @challenge, user_challenge: @user_challenge }),
            turbo_stream.replace("points-display", partial: "shared/points_badge", locals: { user_points: current_user.user_points.reload }),
            turbo_stream.append("point-animations", "<div data-controller='points' data-points-value='#{points}' class='point-pop'>+#{points} pts</div>")
          ]
        end
        format.html { redirect_to daily_challenges_path, notice: "+#{points} pts ! Défi complété !" }
      end
    else
      redirect_to daily_challenges_path, alert: "Défi déjà complété."
    end
  end
end
