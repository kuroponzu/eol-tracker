class NotificationDispatchJob < ApplicationJob
  queue_as :default

  def perform(today: Date.current)
    Team.includes(:notification_rule, subscriptions: [ :product, :product_cycle ]).find_each do |team|
      rule = team.notification_rule
      next unless rule
      thresholds = rule.thresholds
      next if thresholds.empty?

      team.subscriptions.each do |subscription|
        eol = subscription.product_cycle.eol_date
        next if eol.nil?
        days_left = (eol - today).to_i
        next if days_left < 0

        threshold = pick_threshold(days_left, thresholds)
        next if threshold.nil?

        dispatch(subscription, threshold)
      end
    end
  end

  private

  # Returns the smallest threshold that is >= days_left.
  # This way, missed runs (e.g. server downtime) still notify on the next run.
  # Example: thresholds = [60,30,14,7]
  #   days_left = 30 -> 30
  #   days_left = 20 -> 30
  #   days_left = 10 -> 14
  #   days_left = 5  -> 7
  #   days_left = 0  -> 7
  def pick_threshold(days_left, thresholds)
    thresholds.sort.find { |t| t >= days_left }
  end

  def dispatch(subscription, threshold)
    return if NotificationLog.exists?(subscription_id: subscription.id, threshold_days: threshold)

    EolMailer.expiring(subscription, threshold).deliver_later
    NotificationLog.create!(
      subscription: subscription,
      threshold_days: threshold,
      sent_at: Time.current
    )
  rescue ActiveRecord::RecordNotUnique
    # Another worker won the race; safe to ignore.
  end
end
