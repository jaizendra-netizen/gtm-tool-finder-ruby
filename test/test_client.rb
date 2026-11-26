# frozen_string_literal: true

require "minitest/autorun"
$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "gtm_tool_finder"

# Live tests against the public API (no key needed).
class TestClient < Minitest::Test
  def setup
    @c = GtmToolFinder::Client.new
  end

  def test_search_returns_entries_and_total
    entries, total = @c.search(q: "enrichment", limit: 5)
    assert_operator total, :>, 0
    assert_operator entries.size, :<=, 5
    assert entries.all? { |e| e.url.start_with?("https://www.onegtmlab.dev/tool-directory") }
  end

  def test_kind_filter
    entries, total = @c.search(kind: "comparison", limit: 3)
    assert_equal 3, entries.size
    assert_operator total, :>=, 90
    assert(entries.all? { |e| e.kind == "comparison" })
  end

  def test_get_entry_and_not_found
    assert_equal "Attio", @c.get_entry("attio").name
    assert_raises(GtmToolFinder::NotFound) { @c.get_entry("no-such-entry-xyz") }
  end

  def test_categories
    cats = @c.categories
    assert_includes cats.map { |c| c["slug"] }, "crm"
  end

  def test_each_entry_follows_pagination
    n = @c.each_entry(kind: "glossary").count
    _entries, total = @c.search(kind: "glossary", limit: 1)
    assert_equal total, n
  end

  def test_bad_arguments
    assert_raises(ArgumentError) { @c.search(kind: "nope") }
    assert_raises(ArgumentError) { @c.search(limit: 500) }
  end
end
