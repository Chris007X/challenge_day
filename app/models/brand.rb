class Brand < ApplicationRecord
  has_many :brand_offers, dependent: :destroy

  validates :name, presence: true
end
