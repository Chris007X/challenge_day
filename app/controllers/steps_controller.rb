class StepsController < ApplicationController
  before_action :set_goal
  before_action :set_step, only: [ :update, :destroy, :complete, :reorder ]

  def create
    @step = @goal.steps.new(step_params)
    if @step.save
      points = PointsService.award_for_step_creation(current_user, @step)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.append("steps-list", partial: "steps/step_brick", locals: { step: @step }),
            turbo_stream.replace("points-display", partial: "shared/points_badge", locals: { user_points: current_user.user_points })
          ]
        end
        format.html { redirect_to @goal }
      end
    else
      render json: { errors: @step.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @step.update(step_params)
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("step_#{@step.id}", partial: "steps/step_brick", locals: { step: @step }) }
        format.html { redirect_to @goal }
      end
    else
      render json: { errors: @step.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @step.destroy
    @goal.recalculate_progress!
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove("step_#{@step.id}") }
      format.html { redirect_to @goal }
    end
  end

  def complete
    @step.update!(status: :completed)
    points = PointsService.award_for_step_completion(current_user, @step)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("step_#{@step.id}", partial: "steps/step_brick", locals: { step: @step }),
          turbo_stream.replace("goal-progress-#{@goal.id}", partial: "goals/progress_bar", locals: { goal: @goal }),
          turbo_stream.replace("points-display", partial: "shared/points_badge", locals: { user_points: current_user.user_points.reload }),
          turbo_stream.append("point-animations", "<div data-controller='points' data-points-value='#{points}' class='point-pop'>+#{points} pts</div>")
        ]
      end
      format.html { redirect_to @goal, notice: "+#{points} pts !" }
    end
  end

  def reorder
    @step.insert_at(params[:position].to_i)
    render json: { ok: true }
  end

  private

  def set_goal
    @goal = current_user.goals.find(params[:goal_id])
  end

  def set_step
    @step = @goal.steps.find(params[:id])
  end

  def step_params
    params.require(:step).permit(:title, :description, :difficulty, :time_required, :sort_mode)
  end
end
