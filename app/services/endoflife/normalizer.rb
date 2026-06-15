module Endoflife
  # Normalizes a raw cycle hash from the endoflife.date API
  # into ProductCycle attributes. Fields like `eol`, `lts`, and `support` may be:
  #   - false  → not applicable (returned as nil)
  #   - true   → already EOL/LTS reached without an explicit date
  #   - String → ISO 8601 date
  module Normalizer
    module_function

    def call(raw)
      eol_value = raw["eol"]
      {
        cycle: raw["cycle"].to_s,
        release_date: parse_date(raw["releaseDate"]),
        eol_date: parse_date(eol_value),
        lts_date: parse_date(raw["lts"]),
        support_end_date: parse_date(raw["support"]),
        latest_version: raw["latest"],
        latest_release_date: parse_date(raw["latestReleaseDate"]),
        extended_support: !!raw["extendedSupport"],
        link: raw["link"],
        already_eol: eol_value == true
      }
    end

    def parse_date(value)
      case value
      when String
        Date.parse(value) rescue nil
      else
        nil
      end
    end
  end
end
