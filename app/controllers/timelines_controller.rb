class TimelinesController < ApplicationController
  before_action :require_current_team!

  def show
    @subscriptions = current_team.subscriptions
                                  .includes(:product, :product_cycle)
                                  .ordered_by_eol
    respond_to do |format|
      format.html
      format.json { render json: timeline_payload(@subscriptions) }
    end
  end

  private

  def timeline_payload(subscriptions)
    today = Date.current
    items = subscriptions.map do |s|
      cycle = s.product_cycle
      start_date = cycle.release_date || (cycle.eol_date && cycle.eol_date - 365) || today
      end_date = cycle.eol_date || (today + 365)
      {
        id: s.id,
        group: "#{s.product.name} #{cycle.cycle}",
        content: "#{s.product.name} #{cycle.cycle}",
        start: start_date,
        end: end_date,
        className: cycle.eol_status.to_s
      }
    end
    { items: items, today: today }
  end
end
