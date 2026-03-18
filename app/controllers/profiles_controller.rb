class ProfilesController < ApplicationController
  def show
    @user_points = current_user.user_points
    @badges = current_user.badges.order("user_badges.earned_at DESC")
    @all_badges = Badge.all
    @recent_transactions = current_user.point_transactions.order(created_at: :desc).limit(10)
    @goals_stats = {
      total: current_user.goals.count,
      completed: current_user.goals.completed.count,
      in_progress: current_user.goals.in_progress.count
    }
  end
end
