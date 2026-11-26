# frozen_string_literal: true

require "json"
require "net/http"
require "uri"

# Client for the free, read-only GTM Tool Finder API that serves the public
# OneGTMLab GTM tool directory (https://www.onegtmlab.dev/tool-directory).
module GtmToolFinder
  BASE_URL = "https://gtm-tool-finder-api.jaizendra.workers.dev"
  KINDS = %w[tool category comparison glossary].freeze

  class Error < StandardError; end
  class NotFound < Error; end

  # One directory entry: id, name, kind, category, url, description.
  Entry = Struct.new(:id, :name, :kind, :category, :url, :description, keyword_init: true)

  class Client
    def initialize(base_url: BASE_URL, open_timeout: 10, read_timeout: 20)
      @base = base_url.chomp("/")
      @open_timeout = open_timeout
      @read_timeout = read_timeout
    end

    # Search the directory. All words in +q+ must appear in the name or description.
    # Returns [entries, total].
    def search(q: nil, kind: nil, category: nil, limit: 20, offset: 0)
      raise ArgumentError, "kind must be one of #{KINDS.join(', ')}" if kind && !KINDS.include?(kind.to_s)
      raise ArgumentError, "limit must be 1..100" unless (1..100).cover?(limit)

      params = { q: q, kind: kind, category: category, limit: limit, offset: offset }.compact
      body = get("/tools", params)
      [body.fetch("data").map { |h| to_entry(h) }, body.fetch("total")]
    end

    # One entry by id, for example "attio". Raises NotFound for an unknown id.
    def get_entry(id)
      to_entry(get("/tools/#{URI.encode_www_form_component(id)}"))
    end

    # The tool categories with tool counts: array of hashes (id, slug, name, url, description, tool_count).
    def categories
      get("/categories").fetch("data")
    end

    # Every entry, following offset pagination 100 at a time.
    def each_entry(**filters)
      return enum_for(:each_entry, **filters) unless block_given?

      offset = 0
      loop do
        page, total = search(**filters, limit: 100, offset: offset)
        page.each { |e| yield e }
        offset += page.size
        break if page.empty? || offset >= total
      end
    end

    private

    def get(path, params = {})
      uri = URI(@base + path)
      uri.query = URI.encode_www_form(params) unless params.empty?
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == "https"
      http.open_timeout = @open_timeout
      http.read_timeout = @read_timeout
      res = http.request(Net::HTTP::Get.new(uri, "Accept" => "application/json", "User-Agent" => "gtm-tool-finder-ruby/0.1.0"))
      case res
      when Net::HTTPSuccess then JSON.parse(res.body)
      when Net::HTTPNotFound then raise NotFound, "not found: #{path}"
      else raise Error, "HTTP #{res.code} for #{path}"
      end
    end

    def to_entry(hash)
      Entry.new(**hash.slice("id", "name", "kind", "category", "url", "description").transform_keys(&:to_sym))
    end
  end
end
