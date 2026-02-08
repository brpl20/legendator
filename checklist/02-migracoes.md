# 02 - Migrações do Banco

## Migration: create_translations
- [ ] `access_token` (string, not null, unique index) — código de recuperação
- [ ] `original_filename` (string, not null)
- [ ] `processed` (boolean, default false)
- [ ] `processed`
- [ ] `source_language` (string, default "en")
- [ ] `target_language` (string, default "pt-BR")
- [ ] `model_used` (string, default "gpt-4o-mini")
- [ ] `subtitle_count` (integer, default 0)
- [ ] `tokens_input` (integer, default 0)
- [ ] `tokens_output` (integer, default 0)
- [ ] `cost_ai` (decimal 10,6, default 0.0)
- [ ] `cost_user` (decimal 10,2, default 0.0)
- [ ] `status` (integer, default 0) — enum: pending_payment, paid, processing, completed, failed, expired
- [ ] `error_message` (text)
- [ ] `processing_time` (float)
- [ ] `email` (string, opcional)
- [ ] timestamps

## Migration: create_payments
- [ ] `translation_id` (references, foreign_key)
- [ ] `pix_txid` (string, unique index)
- [ ] `pix_copia_e_cola` (string)
- [ ] `pix_qr_code_base64` (text)
- [ ] `amount_brl` (decimal 10,2, not null)
- [ ] `status` (integer, default 0) — enum: pending, confirmed, failed, refunded
- [ ] `paid_at` (datetime)
- [ ] `expires_at` (datetime)
- [ ] timestamps

## Executar
- [ ] `rails db:create`
- [ ] `rails db:migrate`
- [ ] Verificar schema no `db/schema.rb`
