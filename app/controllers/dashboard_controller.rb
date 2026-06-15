class DashboardController < ApplicationController
  before_action :require_current_team!

  def show
    @subscriptions = current_team.subscriptions
                                  .includes(:product, :product_cycle)
                                  .ordered_by_eol
  end
end
