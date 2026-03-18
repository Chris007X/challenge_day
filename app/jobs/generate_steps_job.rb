class GenerateStepsJob < ApplicationJob
  queue_as :default

  def perform(goal_id)
    goal = Goal.find(goal_id)
    return if goal.steps.any?

    result = AiStepGenerator.new(goal).call

    ActiveRecord::Base.transaction do
      result[:steps].each do |step_data|
        goal.steps.create!(step_data)
      end
      goal.update!(ai_generated_steps: true)
    end

    PointsService.award_for_goal_creation(goal.user, goal)

    Turbo::StreamsChannel.broadcast_replace_to(
      "goal_#{goal_id}_steps",
      target: "steps-container",
      partial: "steps/steps_list",
      locals: { goal: goal }
    )
  rescue ActiveRecord::RecordNotFound
    Rails.logger.error("GenerateStepsJob: Goal #{goal_id} not found")
  rescue => e
    Rails.logger.error("GenerateStepsJob error for goal #{goal_id}: #{e.message}")
    raise
  end
end
