class SubscriptionsController < ApplicationController
  before_action :require_current_team!

  def create
    cycle = ProductCycle.find(params[:product_cycle_id])
    sub = current_team.subscriptions.find_or_initialize_by(product_cycle: cycle)
    sub.product = cycle.product
    sub.note = params[:note]
    sub.save!
    redirect_back fallback_location: root_path, notice: "購読しました"
  end

  def destroy
    sub = current_team.subscriptions.find(params[:id])
    sub.destroy!
    redirect_back fallback_location: root_path, notice: "購読を解除しました"
  end
end
