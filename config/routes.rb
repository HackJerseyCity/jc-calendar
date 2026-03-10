Rails.application.routes.draw do
  root "home#index"

  resources :agencies, only: :show

  # Authentication
  get  "sign_in", to: "sessions#new"
  post "sign_in", to: "sessions#create"
  delete "sign_out", to: "sessions#destroy"

  # Admin
  namespace :admin do
    get "/", to: "dashboard#show", as: :root
    resources :agencies, only: [:index, :show, :new, :create, :edit, :update] do
      post :scrape_now, on: :member
    end
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
