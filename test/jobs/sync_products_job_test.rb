require "test_helper"

class SyncProductsJobTest < ActiveJob::TestCase
  test "creates Product and ProductCycle records from API response" do
    stub_request(:get, "https://endoflife.date/api/all.json")
      .to_return(status: 200, body: %(["nodejs"]), headers: { "Content-Type" => "application/json" })

    stub_request(:get, "https://endoflife.date/api/nodejs.json")
      .to_return(status: 200, body: %([
        {"cycle":"20","releaseDate":"2023-04-18","eol":"2026-04-30","lts":"2023-10-24","support":"2024-10-22","latest":"20.10.0","latestReleaseDate":"2023-11-22","extendedSupport":false}
      ]), headers: { "Content-Type" => "application/json" })

    SyncProductsJob.perform_now

    product = Product.find_by(slug: "nodejs")
    assert_not_nil product
    assert_equal "Nodejs", product.name
    assert_not_nil product.last_synced_at

    cycle = product.product_cycles.find_by(cycle: "20")
    assert_not_nil cycle
    assert_equal Date.new(2026, 4, 30), cycle.eol_date
    assert_equal "20.10.0", cycle.latest_version
  end

  test "is idempotent on second run" do
    stub_request(:get, "https://endoflife.date/api/all.json")
      .to_return(status: 200, body: %(["nodejs"]))
    stub_request(:get, "https://endoflife.date/api/nodejs.json")
      .to_return(status: 200, body: %([{"cycle":"20","eol":"2026-04-30"}]))

    SyncProductsJob.perform_now
    SyncProductsJob.perform_now

    assert_equal 1, Product.count
    assert_equal 1, ProductCycle.count
  end

  test "skips slug on client error and continues with others" do
    stub_request(:get, "https://endoflife.date/api/all.json")
      .to_return(status: 200, body: %(["broken","nodejs"]))
    stub_request(:get, "https://endoflife.date/api/broken.json").to_return(status: 500)
    stub_request(:get, "https://endoflife.date/api/nodejs.json")
      .to_return(status: 200, body: %([{"cycle":"20","eol":"2026-04-30"}]))

    SyncProductsJob.perform_now

    assert_nil Product.find_by(slug: "broken")&.last_synced_at
    assert_not_nil Product.find_by(slug: "nodejs")&.last_synced_at
  end
end
