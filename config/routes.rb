# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Dashboards (volunteer + admin layout)
  get "volunteer_dashboard", to: "volunteer_dashboard#index", as: :volunteer_dashboard
  get "admin/dashboard", to: "admin_dashboard#index", as: :admin_dashboard

  # Scaffold: volunteers, events, assignments
  resources :volunteers
  resources :events do
    member do
      get :assignment_requests, to: "assignments#event_requests"
    end
  end
  resources :assignments do
    member do
      patch :withdraw
    end
  end

  # Auth (from remote)
  root "sessions#new"
  get "/login", to: "sessions#new"
  post "/login", to: "sessions#create"
  delete "/logout", to: "sessions#destroy"
  get "/volunteer/register", to: "volunteers#new", as: :new_volunteer_registration
  post "/volunteer/register", to: "volunteers#create", as: :volunteer_registration
end
