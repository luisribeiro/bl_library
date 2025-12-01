Rails.application.config.to_prepare do
  Dir[Rails.root.join('app/domain/**/*.rb')].each { |f| require f }
  Dir[Rails.root.join('app/application/**/*.rb')].each { |f| require f }
  Dir[Rails.root.join('app/infrastructure/**/*.rb')].each { |f| require f }
end

