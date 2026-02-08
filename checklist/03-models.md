# 03 - Models

## Translation (app/models/translation.rb)
- [ ] `has_one :payment, dependent: :destroy`
- [ ] `has_one_attached :original_file`
- [ ] `has_one_attached :translated_file`
- [ ] Enum `status`: pending_payment, paid, processing, completed, failed, expired
- [ ] Validação: `original_filename` presence
- [ ] Validação: `target_language` presence
- [ ] Validação: `access_token` presence + uniqueness
- [ ] Validação custom: arquivo deve ser `.srt` e max 5MB
- [ ] `before_validation :generate_access_token, on: :create`
- [ ] Constante `SUPPORTED_LANGUAGES` (pt-BR, pt-PT, es, fr, de, it, ja, ko, zh)
- [ ] Constante `AVAILABLE_MODELS` (gpt-4o-mini, gpt-4o, claude-3-haiku, claude-sonnet-4.5)
- [ ] Método `formatted_code` → retorna "LEG-XXXXXX"
- [ ] Método privado `generate_access_token` → `SecureRandom.alphanumeric(6).upcase`

## Payment (app/models/payment.rb)
- [ ] `belongs_to :translation`
- [ ] Enum `status`: pending, confirmed, failed, refunded
- [ ] Método `expired?` → verifica `expires_at < Time.current`

## Verificações
- [ ] `Translation.create!` gera access_token automaticamente
- [ ] `Translation.new.valid?` falha sem campos obrigatórios
- [ ] Associação Translation ↔ Payment funciona no console
