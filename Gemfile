# frozen_string_literal: true

source "https://rubygems.org"

# Specify your gem's dependencies in query_packwerk.gemspec
gemspec

gem "irb"
gem "pry"

gem "packs-specification"

gem "rake", "~> 13.4"
gem "rspec", "~> 3.13"

gem "rubocop", "~> 1.92"
gem "rubocop-gusto", require: false
gem "rubocop-performance", "~> 1.27"
gem "rubocop-sorbet", "~> 0.17"

gem "sorbet"
gem "tapioca"

# Unreleased fix for parsing `...` params (Shopify/rbi#625), needed by tapioca's RBS rewriter on herb 0.11
gem "rbi", github: "Shopify/rbi"
