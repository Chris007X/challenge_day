class GoalBrandOffer < ApplicationRecord
  belongs_to :goal
  belongs_to :brand_offer

  validates :brand_offer_id, uniqueness: { scope: :goal_id }
end
