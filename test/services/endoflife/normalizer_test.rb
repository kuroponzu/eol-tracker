require "test_helper"

class Endoflife::NormalizerTest < ActiveSupport::TestCase
  test "parses iso date strings" do
    raw = {
      "cycle" => "20",
      "releaseDate" => "2023-04-18",
      "eol" => "2026-04-30",
      "lts" => "2023-10-24",
      "support" => "2024-10-22",
      "latest" => "20.10.0",
      "latestReleaseDate" => "2023-11-22",
      "extendedSupport" => false
    }
    attrs = Endoflife::Normalizer.call(raw)

    assert_equal "20", attrs[:cycle]
    assert_equal Date.new(2023, 4, 18), attrs[:release_date]
    assert_equal Date.new(2026, 4, 30), attrs[:eol_date]
    assert_equal Date.new(2023, 10, 24), attrs[:lts_date]
    assert_equal "20.10.0", attrs[:latest_version]
    assert_equal false, attrs[:already_eol]
  end

  test "treats eol=true as already_eol with nil eol_date" do
    raw = { "cycle" => "12", "eol" => true, "releaseDate" => "2019-04-23" }
    attrs = Endoflife::Normalizer.call(raw)

    assert_nil attrs[:eol_date]
    assert_equal true, attrs[:already_eol]
  end

  test "treats eol=false as nil eol_date and not already_eol" do
    raw = { "cycle" => "1", "eol" => false }
    attrs = Endoflife::Normalizer.call(raw)

    assert_nil attrs[:eol_date]
    assert_equal false, attrs[:already_eol]
  end

  test "handles missing optional fields" do
    raw = { "cycle" => "rolling" }
    attrs = Endoflife::Normalizer.call(raw)

    assert_equal "rolling", attrs[:cycle]
    assert_nil attrs[:release_date]
    assert_nil attrs[:lts_date]
    assert_equal false, attrs[:extended_support]
  end
end
