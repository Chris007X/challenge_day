class GoalsController < ApplicationController
  before_action :set_goal, only: [ :show, :edit, :update, :destroy, :generate_steps, :abandon ]

  def index
    redirect_to later_path
  end

  def show
    @steps = @goal.steps.includes(:sub_steps, :quizzes)
    @brand_offers = @goal.category ? BrandOffer.active.for_category(@goal.category_id).includes(:brand).limit(3) : []
  end

  def new
    @goal = current_user.goals.new
    @categories = Category.all.order(:name)
  end

  def create
    @goal = current_user.goals.new(goal_params)
    if @goal.save
      PointsService.award_for_goal_creation(current_user, @goal)
      GenerateStepsJob.perform_later(@goal.id) if @goal.ai_generated_steps
      redirect_to @goal, notice: "+10 pts ! Votre objectif a été créé."
    else
      @categories = Category.all.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @categories = Category.all.order(:name)
  end

  def update
    if @goal.update(goal_params)
      redirect_to @goal, notice: "Objectif mis à jour."
    else
      @categories = Category.all.order(:name)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @goal.destroy
    redirect_to later_path, notice: "Objectif supprimé."
  end

  def generate_steps
    GenerateStepsJob.perform_later(@goal.id)
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "steps-container",
          partial: "goals/loading_steps"
        )
      end
      format.html { redirect_to @goal }
    end
  end

  def abandon
    @goal.update!(status: :abandoned)
    redirect_to later_path, notice: "Objectif abandonné."
  end

  private

  def set_goal
    @goal = current_user.goals.find(params[:id])
  end

  def goal_params
    params.require(:goal).permit(
      :title, :description, :goal_type, :term, :category_id,
      :time_available, :mood, :target_date, :ai_generated_steps
    )
  end
end
