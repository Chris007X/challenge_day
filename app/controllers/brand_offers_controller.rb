class BrandOffersController < ApplicationController
  def index
    @brand_offers = BrandOffer.active.includes(:brand).order(:points_required)
  end

  def show
    @brand_offer = BrandOffer.includes(:brand).find(params[:id])
  end
end
