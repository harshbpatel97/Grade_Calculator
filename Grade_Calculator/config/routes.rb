Rails.application.routes.draw do
  root 'users#new'

  resources :sessions, only: [:new, :create]
  resources :users, except: [:index]
  resources :grades, only: [:create]
  get 'signup', to: 'users#new', as: 'signup'
  get 'login', to: 'sessions#new', as: 'login'
  delete 'logout', to: 'sessions#destroy', as: 'logout'

  get 'calculator/gradeCalculator'
  get 'calculator/gradeTable'
end
