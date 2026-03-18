class OnboardingSessionsController < ApplicationController
  skip_before_action :authenticate_user!

  def new
    @onboarding_session = OnboardingSession.new
  end

  def create
    @onboarding_session = OnboardingSession.create!
    render json: { token: @onboarding_session.session_token, id: @onboarding_session.id }
  rescue => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def advance
    @onboarding_session = find_session
    return render json: { error: "Session not found" }, status: :not_found unless @onboarding_session

    case @onboarding_session.step
    when 2
      # Generate AI steps from raw goal
      @onboarding_session.update!(raw_goal: params[:raw_goal]) if params[:raw_goal].present?
      generate_steps_for_session
    when 3
      # Generate quiz
      generate_quiz_for_session
    end

    @onboarding_session.advance_step!
    render json: {
      step: @onboarding_session.step,
      generated_steps: @onboarding_session.steps_data,
      quiz_questions: @onboarding_session.quiz_questions
    }
  end

  def complete
    @onboarding_session = find_session
    return redirect_to start_onboarding_path unless @onboarding_session

    user = build_user_from_params
    if user.save
      transfer_session_to_user(user)
      sign_in(user)
      @onboarding_session.update!(completed: true)
      redirect_to today_path, notice: "Bienvenue dans votre spirale, #{user.email.split('@').first}!"
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def find_session
    OnboardingSession.find_by(session_token: params[:id])
  end

  def generate_steps_for_session
    raw = @onboarding_session.raw_goal.to_s
    return if raw.blank?

    mock_goal = OpenStruct.new(
      title: raw,
      description: nil,
      term: "short",
      short?: true,
      time_available: nil,
      mood: "neutral",
      category: nil
    )
    result = AiStepGenerator.new(mock_goal).call
    @onboarding_session.update!(generated_steps: result[:steps])
  end

  def generate_quiz_for_session
    raw = @onboarding_session.raw_goal.to_s
    return if raw.blank?

    result = AiQuizGenerator.new(raw).call
    pending_pts = result[:questions].sum { |q| q[:points_value].to_i }
    @onboarding_session.update!(quiz_data: result[:questions], pending_points: pending_pts)
  end

  def build_user_from_params
    User.new(
      email: params[:email],
      password: params[:password],
      password_confirmation: params[:password_confirmation]
    )
  end

  def transfer_session_to_user(user)
    return if @onboarding_session.raw_goal.blank?

    goal = user.goals.create!(
      title: @onboarding_session.raw_goal,
      term: :short,
      source: :app_suggested,
      mood: :neutral,
      ai_generated_steps: true
    )

    @onboarding_session.steps_data.each_with_index do |step_data, i|
      goal.steps.create!(
        title: step_data["title"] || step_data[:title],
        description: step_data["description"] || step_data[:description],
        difficulty: (step_data["difficulty"] || step_data[:difficulty] || 1).to_i,
        time_required: (step_data["time_required"] || step_data[:time_required] || 30).to_i,
        points_value: (step_data["points_value"] || step_data[:points_value] || 20).to_i,
        position: i + 1
      )
    end

    # Award pending points from quiz + goal creation
    PointsService.award_for_goal_creation(user, goal)
    pending = @onboarding_session.pending_points.to_i
    PointsService.award_for_onboarding(user, pending) if pending > 0

    # Award first badge
    Badge.check_and_award!(user)
  end
end
