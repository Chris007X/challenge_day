class OnboardingSession < ApplicationRecord
  validates :session_token, presence: true, uniqueness: true

  before_validation :generate_token, on: :create

  def advance_step!
    increment!(:step)
  end

  def steps_data
    generated_steps.is_a?(Array) ? generated_steps : []
  end

  def quiz_questions
    quiz_data.is_a?(Array) ? quiz_data : []
  end

  private

  def generate_token
    self.session_token ||= SecureRandom.urlsafe_base64(32)
  end
end
