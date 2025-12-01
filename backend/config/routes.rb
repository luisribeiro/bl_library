Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'

  devise_for :users,
             path: 'api/v1/auth',
             path_names: {
               sign_in: 'login',
               sign_out: 'logout',
               registration: 'signup'
             },
             controllers: {
               sessions: 'api/v1/sessions',
               registrations: 'api/v1/registrations',
               passwords: 'api/v1/passwords'
             }

  namespace :api do
    namespace :v1 do
      get 'health', to: 'health#show'

      resources :books

      resources :borrowings, only: %i[index create] do
        member do
          patch :return
        end
      end

      resources :users, only: %i[index show update destroy]

      get 'dashboard', to: 'dashboards#show'
    end
  end
end
