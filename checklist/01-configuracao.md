# 01 - Configuração

## Routes (config/routes.rb)
- [ ] `root "pages#home"`
- [ ] `resources :translations, only: [:new, :create, :show]` com `member { get :download }`
- [ ] `get "recover"` → `translations#recover_form`
- [ ] `post "recover"` → `translations#recover`
- [ ] `post "webhooks/pix"` → `webhooks#pix`

## Initializer ruby_llm (config/initializers/ruby_llm.rb)
- [ ] Configurar `openai_api_key` via credentials
- [ ] Configurar `anthropic_api_key` via credentials

## Credentials (rails credentials:edit)
- [ ] `openai.api_key`
- [ ] `anthropic.api_key`
- [ ] `pix.base_url`
- [ ] `pix.client_id`
- [ ] `pix.client_secret`
- [ ] `pix.chave_pix`
- [ ] `pricing.markup_percentage` (ex: 200 = cobra 3x o custo)

## Solid Queue
- [ ] `bin/rails generate solid_queue:install`
- [ ] `rails db:migrate` (migração do Solid Queue)

## Active Storage
- [ ] `rails active_storage:install`
- [ ] `rails db:migrate`
