# -*- encoding: utf-8 -*-
# stub: xero-ruby 15.0.0 ruby lib

Gem::Specification.new do |s|
  s.name = "xero-ruby".freeze
  s.version = "15.0.0".freeze

  s.required_rubygems_version = Gem::Requirement.new(">= 0".freeze) if s.respond_to? :required_rubygems_version=
  s.require_paths = ["lib".freeze]
  s.authors = ["Xero API Team".freeze]
  s.date = "2026-05-07"
  s.description = "Xero API OAuth2.0 SDK - Ruby Gem".freeze
  s.email = ["api@xero.com".freeze]
  s.homepage = "https://developer.xero.com".freeze
  s.licenses = ["Unlicense".freeze]
  s.required_ruby_version = Gem::Requirement.new(">= 2.3".freeze)
  s.rubygems_version = "3.4.1".freeze
  s.summary = "Xero Accounting API Ruby Gem".freeze

  s.installed_by_version = "3.5.22".freeze

  s.specification_version = 4

  s.add_runtime_dependency(%q<faraday>.freeze, [">= 2.0".freeze, "< 3.0".freeze])
  s.add_runtime_dependency(%q<json>.freeze, ["~> 2.1".freeze, ">= 2.1.0".freeze])
  s.add_runtime_dependency(%q<json-jwt>.freeze, ["~> 1.16".freeze, ">= 1.16.3".freeze])
  s.add_development_dependency(%q<rspec>.freeze, ["~> 3.6".freeze, ">= 3.6.0".freeze])
end
