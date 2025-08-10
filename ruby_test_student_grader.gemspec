# frozen_string_literal: true

require_relative "lib/ruby_test_student_grader/version"

Gem::Specification.new do |spec|

  spec.name          = "ruby_test_student_grader"
  spec.version       = RubyTestStudentGrader::VERSION
  spec.authors       = ["jtvaldivia"]
  spec.email         = ["josevaldivia9@gmail.com"]

  spec.summary       = "Generate student test reports (HTML/CSV, optional PDF), class index, and basic code similarity."
  spec.description   = "Ruby gem to generate automated test reports for academic assignments with HTML templates, CSV export, optional PDF (via prawn), class-wide reporting, and basic Jaccard code similarity."
  spec.homepage      = "https://github.com/jtvaldivia/ruby-grader"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/jtvaldivia/ruby-grader"
  spec.metadata["changelog_uri"] = "https://github.com/jtvaldivia/ruby-grader/blob/master/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
  ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
    f.start_with?(*%w[bin/ Gemfile .gitignore test/ .github/ .rubocop.yml scripts/])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Runtime dependencies
  # csv will stop being a default gem on Ruby 3.4+: declare explicitly
  spec.add_dependency "csv", "~> 3.2"

  # Development dependencies (not required at runtime)
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "minitest", "~> 5.16"
  spec.add_development_dependency "rubocop", "~> 1.21"
  # Optional PDF export support for local development/testing
  spec.add_development_dependency "prawn", "~> 2.5"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
