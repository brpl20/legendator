# 00 - Setup Inicial

## Rails New
- [ ] `rails new legendator -d postgresql -c tailwind`
- [ ] `cd legendator`

## Gemfile
- [ ] Adicionar `ruby_llm` (IA multi-provider com pricing embutido)
- [ ] Adicionar `solid_queue` (background jobs sem Redis)
- [ ] Adicionar `cob_pix` ou gem de integração PIX
- [ ] Adicionar `rspec-rails` e `factory_bot_rails` no grupo test
- [ ] Não adicionar Devise (zero cadastro)
- [ ] Não adicionar Sidekiq/Redis
- [ ] `bundle install`

## Verificações
- [ ] App roda com `bin/dev`
- [ ] PostgreSQL conectado
- [ ] Tailwind CSS funcionando
