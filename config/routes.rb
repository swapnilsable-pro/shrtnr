Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"

  resources :short_urls, param: :short_code, only: :create do
    collection do
      post :batch
    end

    member do
      patch :deactivate
    end
  end

  namespace :short_urls do
    get :analytics, to: "analytics#index"
  end

  get "/r/:short_code", to: "redirects#show", as: :redirect_short_url
end
