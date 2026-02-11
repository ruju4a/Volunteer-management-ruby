# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Scaffold: volunteers, events, assignments
  resources :volunteers
  resources :events
  resources :assignments

  root "volunteers#index"
end
