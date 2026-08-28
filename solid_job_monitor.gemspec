require_relative "lib/mission_control/jobs/version"

Gem::Specification.new do |spec|
  spec.name = "solid_job_monitor"
  spec.version = MissionControl::Jobs::VERSION
  spec.authors = [ "Mohammad Forouzani" ]
  spec.email = [ "m@forouzani.com" ]
  spec.summary = "Track the progress of Solid Queue jobs and stop them if you need to."
  spec.license = "MIT"
  spec.homepage = "https://github.com/mamady/solid_job_monitor"
  spec.required_ruby_version = ">= 3.2"
  spec.metadata = {
    "homepage_uri"        => spec.homepage,
    "source_code_uri"     => "https://github.com/mamady/solid_job_monitor",
    "changelog_uri"       => "https://github.com/mamady/solid_job_monitor/releases"
  }

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md"]
  end

  rails_version = ">= 7.1"
  spec.add_dependency "activerecord", rails_version
  spec.add_dependency "activejob", rails_version
  spec.add_dependency "actionpack", rails_version
  spec.add_dependency "actioncable", rails_version
  spec.add_dependency "railties", rails_version
  spec.add_dependency "importmap-rails", ">= 1.2.1"
  spec.add_dependency "turbo-rails"
  spec.add_dependency "stimulus-rails"
  spec.add_dependency "irb", "~> 1.13"

  spec.add_development_dependency "resque"
  spec.add_development_dependency "solid_queue", "~> 1.0.1"
  spec.add_development_dependency "selenium-webdriver"
  spec.add_development_dependency "resque-pause"
  spec.add_development_dependency "mocha"
  spec.add_development_dependency "debug"
  spec.add_development_dependency "redis"
  spec.add_development_dependency "redis-namespace"
  spec.add_development_dependency "rubocop", "~> 1.52.0"
  spec.add_development_dependency "rubocop-performance"
  spec.add_development_dependency "rubocop-rails-omakase"
  spec.add_development_dependency "better_html"
  spec.add_development_dependency "propshaft"
  spec.add_development_dependency "sqlite3"
  spec.add_development_dependency "puma"
end
