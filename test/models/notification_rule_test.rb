require "test_helper"

class NotificationRuleTest < ActiveSupport::TestCase
  setup do
    @team = Team.create!(name: "Acme")
    @rule = @team.notification_rule
  end

  test "default thresholds and recipients" do
    assert_equal [ 60, 30, 14, 7 ], @rule.thresholds
    assert_equal [], @rule.recipients
  end

  test "thresholds= stores JSON and reads sorted desc unique" do
    @rule.thresholds = [ 7, 30, 7, 14 ]
    @rule.save!
    @rule.reload
    assert_equal [ 30, 14, 7 ], @rule.thresholds
  end

  test "effective_recipients falls back to team members" do
    user = User.create!(email: "bob@example.com", name: "Bob", google_uid: "uid-bob")
    Membership.create!(team: @team, user: user, role: "member")
    assert_equal [ "bob@example.com" ], @rule.effective_recipients
  end

  test "effective_recipients uses explicit list when present" do
    @rule.recipients = [ "ops@example.com" ]
    @rule.save!
    assert_equal [ "ops@example.com" ], @rule.effective_recipients
  end
end
