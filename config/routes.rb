Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Auth (OmniAuth handles POST /auth/:provider)
  get "/auth/:provider/callback", to: "sessions#create"
  get "/auth/failure", to: "sessions#failure"
  delete "/sign_out", to: "sessions#destroy", as: :sign_out

  # Public landing
  get "/welcome", to: "welcome#index", as: :welcome

  # App
  resource :dashboard, only: :show, controller: "dashboard"
  resources :teams, only: [ :index, :new, :create, :show, :update ] do
    member do
      post :switch
    end
    resources :memberships, only: [ :create, :destroy ]
  end

  resources :products, only: [ :index, :show ]
  resources :subscriptions, only: [ :create, :destroy ]
  resource :timeline, only: :show, controller: "timelines"
  resource :notification_rule, only: [ :show, :update ]

  root "dashboard#show"
end
