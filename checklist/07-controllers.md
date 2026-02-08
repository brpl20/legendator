# 07 - Controllers

## PagesController (app/controllers/pages_controller.rb)
- [ ] Action `home` (root page)

## TranslationsController (app/controllers/translations_controller.rb)
- [ ] Action `new` — formulário de upload
- [ ] Action `create`:
  - [ ] Cria Translation com params permitidos (original_file, target_language, model_used, email)
  - [ ] Seta `original_filename` a partir do upload
  - [ ] Estima custo via `CostCalculator.estimate`
  - [ ] Gera cobrança PIX via `PixService.create_charge`
  - [ ] Redirect para `show`
  - [ ] Render `:new` com erros se falhar
- [ ] Action `show` — busca por `access_token`
- [ ] Action `download`:
  - [ ] Verifica status `completed` e arquivo attached
  - [ ] Redirect para download do blob
  - [ ] Redirect com alert se não pronto
- [ ] Action `recover_form` (GET /recover)
- [ ] Action `recover` (POST /recover):
  - [ ] Limpa código digitado (upcase, remove "LEG-")
  - [ ] Busca Translation por `access_token`
  - [ ] Redirect se encontrar, flash error se não
- [ ] Método privado `resolve_token` — aceita ID numérico ou access_token

## WebhooksController (app/controllers/webhooks_controller.rb)
- [ ] `skip_forgery_protection`
- [ ] Action `pix`:
  - [ ] Recebe dados do webhook
  - [ ] Chama `PixService.confirm_payment`
  - [ ] Retorna `head :ok` ou `head :not_found`
- [ ] Validar autenticidade do webhook (mTLS ou assinatura)

## Verificações
- [ ] GET / → página home
- [ ] GET /translations/new → formulário
- [ ] POST /translations → cria e redireciona
- [ ] GET /translations/:token → mostra status
- [ ] GET /recover → formulário de recuperação
- [ ] POST /recover → busca por código
