# gtm-tool-finder-ruby

A small Ruby client and command-line tool for the free, read-only
[GTM Tool Finder API](https://gtm-tool-finder-api.jaizendra.workers.dev), which serves the public
[OneGTMLab GTM tool directory](https://www.onegtmlab.dev/tool-directory): API reviews of sales and marketing tools,
head-to-head comparisons and plain-English glossary terms. No API key, no sign-up. Standard library only (`net/http`, `json`).

## Use

```ruby
require "gtm_tool_finder"

client = GtmToolFinder::Client.new

entries, total = client.search(q: "enrichment", kind: "tool", limit: 5)
entries.each { |e| puts "#{e.name} #{e.url}" }

client.get_entry("attio").description
client.categories.map { |c| [c["slug"], c["tool_count"]] }

# every comparison, following the API's offset pagination (100 per page)
client.each_entry(kind: "comparison") { |e| puts e.name }
```

## Command line

```bash
bin/gtm-tool-finder apollo
bin/gtm-tool-finder --kind comparison --limit 5 clay
bin/gtm-tool-finder --categories
bin/gtm-tool-finder --get attio --json
```

## Test

```bash
ruby test/test_client.rb
```

The tests call the live API, so they need an internet connection.

## API

`GET /tools?q=&kind=&category=&limit=&offset=` (`kind` is `tool`, `category`, `comparison` or `glossary`; `limit` 1 to 100),
`GET /tools/{id}`, `GET /categories`, `GET /openapi.json`.

Built by [OneGTMLab](https://www.onegtmlab.dev), a GTM engineering agency. MIT licensed.
