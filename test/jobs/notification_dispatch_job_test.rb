require "test_helper"
require "action_mailer/test_helper"

class NotificationDispatchJobTest < ActiveJob::TestCase
  include ActionMailer::TestHelper
  setup do
    @team = Team.create!(name: "Acme")
    @user = User.create!(email: "alice@example.com", name: "Alice", google_uid: "uid1")
    Membership.create!(team: @team, user: @user, role: "admin")
    @product = Product.create!(slug: "nodejs", name: "Node.js")
  end

  test "sends email when days_left matches a threshold" do
    cycle = @product.product_cycles.create!(cycle: "20", eol_date: Date.current + 30.days)
    sub = @team.subscriptions.create!(product: @product, product_cycle: cycle)

    assert_emails 1 do
      perform_enqueued_jobs do
        NotificationDispatchJob.perform_now
      end
    end

    log = NotificationLog.find_by(subscription: sub, threshold_days: 30)
    assert_not_nil log
  end

  test "does not double-send for the same threshold" do
    cycle = @product.product_cycles.create!(cycle: "20", eol_date: Date.current + 30.days)
    sub = @team.subscriptions.create!(product: @product, product_cycle: cycle)
    NotificationLog.create!(subscription: sub, threshold_days: 30, sent_at: 1.day.ago)

    assert_emails 0 do
      perform_enqueued_jobs do
        NotificationDispatchJob.perform_now
      end
    end
  end

  test "skips subscriptions whose eol_date is nil" do
    cycle = @product.product_cycles.create!(cycle: "rolling", eol_date: nil)
    @team.subscriptions.create!(product: @product, product_cycle: cycle)

    assert_emails 0 do
      perform_enqueued_jobs do
        NotificationDispatchJob.perform_now
      end
    end
  end

  test "fires the highest threshold for multiple unfired thresholds when day is missed" do
    # eol is 10 days away; thresholds are [60,30,14,7]
    # The highest unfired threshold above 10 is 14 -> fire it.
    cycle = @product.product_cycles.create!(cycle: "20", eol_date: Date.current + 10.days)
    sub = @team.subscriptions.create!(product: @product, product_cycle: cycle)

    assert_emails 1 do
      perform_enqueued_jobs do
        NotificationDispatchJob.perform_now
      end
    end

    assert NotificationLog.exists?(subscription: sub, threshold_days: 14)
    assert_not NotificationLog.exists?(subscription: sub, threshold_days: 7)
  end
end
