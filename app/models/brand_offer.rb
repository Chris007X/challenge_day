class BrandOffer < ApplicationRecord
  belongs_to :brand
  has_many :goal_brand_offers, dependent: :destroy
  has_many :goals, through: :goal_brand_offers

  validates :title, presence: true

  scope :active, -> { where(active: true) }
  scope :for_category, ->(category_id) { where("category_ids @> ARRAY[?]::integer[]", category_id) }
end
