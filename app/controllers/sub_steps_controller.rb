class SubStepsController < ApplicationController
  before_action :set_goal
  before_action :set_step
  before_action :set_sub_step, only: [ :update, :destroy, :complete ]

  def create
    @sub_step = @step.sub_steps.new(sub_step_params)
    if @sub_step.save
      PointsService.award_for_step_creation(current_user, @sub_step)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.append("sub-steps-#{@step.id}", partial: "sub_steps/sub_step", locals: { sub_step: @sub_step })
        end
        format.html { redirect_to @goal }
      end
    else
      render json: { errors: @sub_step.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    @sub_step.update(sub_step_params)
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace("sub_step_#{@sub_step.id}", partial: "sub_steps/sub_step", locals: { sub_step: @sub_step }) }
      format.html { redirect_to @goal }
    end
  end

  def destroy
    @sub_step.destroy
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove("sub_step_#{@sub_step.id}") }
      format.html { redirect_to @goal }
    end
  end

  def complete
    @sub_step.update!(status: :completed)
    points = PointsService.award_for_sub_step_completion(current_user, @sub_step)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("sub_step_#{@sub_step.id}", partial: "sub_steps/sub_step", locals: { sub_step: @sub_step }),
          turbo_stream.replace("goal-progress-#{@goal.id}", partial: "goals/progress_bar", locals: { goal: @goal }),
          turbo_stream.replace("points-display", partial: "shared/points_badge", locals: { user_points: current_user.user_points.reload }),
          turbo_stream.append("point-animations", "<div data-controller='points' data-points-value='#{points}' class='point-pop'>+#{points} pts</div>")
        ]
      end
      format.html { redirect_to @goal }
    end
  end

  private

  def set_goal
    @goal = current_user.goals.find(params[:goal_id])
  end

  def set_step
    @step = @goal.steps.find(params[:step_id])
  end

  def set_sub_step
    @sub_step = @step.sub_steps.find(params[:id])
  end

  def sub_step_params
    params.require(:sub_step).permit(:title, :description, :difficulty, :time_required)
  end
end
