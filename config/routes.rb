Rails.application.routes.draw do
  root "authentication_screens#login"
  get "login", to: "authentication_screens#login", as: :login
  post "login", to: "authentication_screens#create_session"
  get "sign_up", to: "authentication_screens#sign_up", as: :sign_up
  post "sign_up", to: "authentication_screens#create_user"
  get "verification", to: "authentication_screens#verification", as: :verification
  post "verification", to: "authentication_screens#verify_email"
  post "verification/resend", to: "authentication_screens#resend_verification", as: :resend_verification
  get "home", to: "authentication_screens#home", as: :home
  get "events/:event_id/event_sessions", to: "event_sessions#index", as: :event_sessions
  get "event_sessions/:event_session_id/reservation", to: "reservations#new", as: :new_reservation
  post "event_sessions/:event_session_id/reservation", to: "reservations#create", as: :reservation
  get "calendar", to: "calendars#show", as: :calendar
  get "calendar/:date", to: "schedules#show", as: :schedule
  post "calendar/:date/schedules", to: "schedules#create", as: :schedules
  patch "calendar/:date/schedules/:id", to: "schedules#update"
  delete "calendar/:date/schedules/:id", to: "schedules#destroy", as: :personal_schedule
  get "mypage", to: "mypages#show", as: :mypage
  get "account", to: "accounts#show", as: :account
  get "account/edit", to: "accounts#edit", as: :edit_account
  get "account/delete", to: "accounts#confirm_destroy", as: :confirm_account_deletion
  patch "account", to: "accounts#update"
  delete "account", to: "accounts#destroy"
  delete "logout", to: "authentication_screens#destroy_session", as: :logout
  get "my_reservations", to: "user_reservations#index", as: :my_reservations
  delete "my_reservations/:id", to: "user_reservations#destroy", as: :cancel_reservation
  get "favorites", to: "favorites#index", as: :favorites
  post "favorites", to: "favorites#create"
  delete "favorites/:id", to: "favorites#destroy", as: :favorite

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
