module Domain
  module Errors; end
  module Entities; end
  module ValueObjects; end
end

module Application
  module Ports; end

  module UseCases
    module Books; end
    module Borrowings; end
    module Dashboards; end
  end
end

module Infrastructure
  module Repositories; end
end

require Rails.root.join('app/domain/errors/base_error.rb')
Rails.root.glob('app/domain/errors/*.rb').each { |f| require f }
Rails.root.glob('app/domain/value_objects/*.rb').each { |f| require f }
Rails.root.glob('app/domain/entities/*.rb').each { |f| require f }
Rails.root.glob('app/application/ports/*.rb').each { |f| require f }
Rails.root.glob('app/application/use_cases/**/*.rb').each { |f| require f }
Rails.root.glob('app/infrastructure/repositories/*.rb').each { |f| require f }
