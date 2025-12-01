# frozen_string_literal: true

namespace :swagger do
  desc 'Generate swagger documentation without running tests'
  task generate: :environment do
    ENV['RSWAG_DRY_RUN'] = 'true'
    sh 'bundle exec rspec --pattern spec/requests/**/*_spec.rb ' \
       '--format Rswag::Specs::SwaggerFormatter --dry-run --order defined'
  end
end
