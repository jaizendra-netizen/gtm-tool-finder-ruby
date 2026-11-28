Gem::Specification.new do |s|
  s.name = "gtm-tool-finder-api"
  s.version = "0.1.0"
  s.summary = "Ruby client for the free GTM Tool Finder API (OneGTMLab GTM tool directory)"
  s.authors = ["OneGTMLab"]
  s.license = "MIT"
  s.homepage = "https://www.onegtmlab.dev/tool-directory"
  s.metadata = { "source_code_uri" => "https://github.com/jaizendra-netizen/gtm-tool-finder-ruby" }
  s.required_ruby_version = ">= 2.7"
  s.files = Dir["lib/**/*.rb", "bin/*", "LICENSE", "README.md"]
  s.bindir = "bin"
  s.executables = ["gtm-tool-finder"]
end
