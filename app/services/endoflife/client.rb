module Endoflife
  class Client
    BASE_URL = "https://endoflife.date/api/".freeze
    USER_AGENT = "eol-tracker (+https://github.com/kuroponzu/eol-tracker)".freeze

    class Error < StandardError; end

    def initialize(connection: nil)
      @connection = connection || default_connection
    end

    # @return [Array<String>] product slugs
    def products
      get_json("all.json")
    end

    # @param slug [String] product slug (e.g. "nodejs")
    # @return [Array<Hash>] cycle entries
    def cycles(slug)
      get_json("#{slug}.json")
    end

    private

    attr_reader :connection

    def get_json(path)
      response = connection.get(path)
      raise Error, "GET #{path} returned #{response.status}" unless response.success?
      JSON.parse(response.body)
    rescue JSON::ParserError => e
      raise Error, "Invalid JSON from #{path}: #{e.message}"
    end

    def default_connection
      Faraday.new(url: BASE_URL, headers: { "User-Agent" => USER_AGENT, "Accept" => "application/json" }) do |f|
        f.adapter Faraday.default_adapter
      end
    end
  end
end
