# frozen_string_literal: true

Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      devise_for :users, controllers: {
        sessions: "api/v1/sessions",
        registrations: "api/v1/registrations"
      }, path: "", path_names: {
        sign_in: "sign_in",
        sign_out: "sign_out",
        registration: "sign_up"
      }

      resource :profile, only: [:show, :update] do
        delete :destroy, on: :collection
      end

      resources :posts do
        resources :comments
      end
    end
  end
end
