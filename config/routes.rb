Rails.application.routes.draw do
  root "chats#show"
  resources :chats, only: [:show, :create]
  resources :payment_methods, only: [:new, :create]
end
