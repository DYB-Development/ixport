Ixport::Engine.routes.draw do
  root "imports#index"
  resources :exports, only: %i[index show] do
    resources :templates, only: %i[new create], controller: "export_templates"
  end
  resources :export_templates, only: %i[show edit update destroy]
  resources :imports, only: %i[new create show] do
    resource :mapping, only: %i[show update]
    resource :preview, only: :show
    resource :run, only: :create
    resources :records, only: :show, controller: "created_records"
  end
end
