class DashboardController < ApplicationController
  def today
    @goals = current_user.goals.for_today.includes(:steps, :category)
    @daily_challenges = DailyChallenge.for_today.includes(:category)
    @user_daily_challenges = current_user.user_daily_challenges
      .joins(:daily_challenge)
      .where(daily_challenges: { challenge_date: Date.current })
      .index_by(&:daily_challenge_id)
  end

  def next
    @goals = current_user.goals.upcoming.includes(:steps, :category)
  end

  def later
    @pagy, @goals = pagy(current_user.goals.active.includes(:steps, :category).order(created_at: :desc))
  end
end
