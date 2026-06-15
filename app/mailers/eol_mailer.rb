class EolMailer < ApplicationMailer
  def expiring(subscription, threshold_days)
    @subscription = subscription
    @team = subscription.team
    @product = subscription.product
    @cycle = subscription.product_cycle
    @threshold_days = threshold_days
    @eol_date = @cycle.eol_date

    recipients = @team.notification_rule&.effective_recipients || []
    return if recipients.blank?

    mail(
      to: recipients,
      subject: "[EOL] #{@product.name} #{@cycle.cycle} が #{threshold_days} 日以内に EOL"
    )
  end
end
