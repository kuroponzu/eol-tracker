require "test_helper"

class EolMailerTest < ActionMailer::TestCase
  test "expiring includes product, cycle, and EOL date" do
    team = Team.create!(name: "Acme")
    user = User.create!(email: "alice@example.com", name: "Alice", google_uid: "uid-mail-1")
    Membership.create!(team: team, user: user, role: "admin")
    product = Product.create!(slug: "nodejs", name: "Node.js")
    cycle = product.product_cycles.create!(cycle: "20", eol_date: Date.current + 14.days)
    sub = team.subscriptions.create!(product: product, product_cycle: cycle, note: "本番 web")

    mail = EolMailer.expiring(sub, 14)
    text = mail.text_part.decoded

    assert_equal [ "alice@example.com" ], mail.to
    assert_match "Node.js", mail.subject
    assert_match "14", mail.subject
    assert_match "Node.js", text
    assert_match "20", text
    assert_match "本番 web", text
  end

  test "expiring with no recipients returns null mail" do
    team = Team.create!(name: "Empty")
    product = Product.create!(slug: "x", name: "X")
    cycle = product.product_cycles.create!(cycle: "1", eol_date: Date.current + 5.days)
    sub = team.subscriptions.create!(product: product, product_cycle: cycle)

    mail = EolMailer.expiring(sub, 7)
    assert_kind_of ActionMailer::Base::NullMail, mail.message
  end
end
