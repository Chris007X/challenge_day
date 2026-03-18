class PointTransaction < ApplicationRecord
  belongs_to :user
  belongs_to :pointable, polymorphic: true, optional: true

  validates :points, presence: true, numericality: { greater_than: 0 }
end
