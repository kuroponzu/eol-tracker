class ProductsController < ApplicationController
  before_action :require_current_team!

  def index
    @query = params[:q].to_s.strip
    @products = Product.search(@query).order(:slug).limit(50)
  end

  def show
    @product = Product.find_by!(slug: params[:id])
    @cycles = @product.product_cycles.order(release_date: :desc)
    @subscribed_cycle_ids = current_team.subscriptions.where(product_id: @product.id).pluck(:product_cycle_id).to_set
  end
end
