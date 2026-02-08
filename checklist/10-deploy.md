# 10 - Deploy e Produção

## Pré-deploy
- [ ] Todas as credentials configuradas (`rails credentials:edit`)
- [ ] PostgreSQL configurado em produção
- [ ] Active Storage configurado (local ou S3/cloud)
- [ ] Solid Queue rodando em produção
- [ ] Webhook PIX configurado no gateway apontando para `/webhooks/pix`

## Deploy
- [ ] `rails db:create db:migrate` em produção
- [ ] `rails active_storage:install` (se ainda não feito)
- [ ] Assets compilados (Tailwind)
- [ ] App respondendo em produção

## Segurança
- [ ] Webhook PIX validado (mTLS ou assinatura do gateway)
- [ ] Rate limiting por IP (para evitar abuse)
- [ ] Arquivo upload limitado a 5MB e apenas .srt
- [ ] HTTPS habilitado
- [ ] `skip_forgery_protection` apenas no WebhooksController

## Monitoramento
- [ ] Logs de erro do TranslateSubtitleJob
- [ ] Translations com status `failed` sendo monitoradas
- [ ] Payments expirados sendo tratados
