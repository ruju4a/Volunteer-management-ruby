# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Scaffold: volunteers, events, assignments
  resources :volunteers
  resources :events
  resources :assignments

  # Auth (from remote)
  root "sessions#new"
  get "/login", to: "sessions#new"
  post "/login", to: "sessions#create"
  delete "/logout", to: "sessions#destroy"
  get "/volunteer/register", to: "volunteers#new", as: :new_volunteer_registration
  post "/volunteer/register", to: "volunteers#create", as: :volunteer_registration
end
