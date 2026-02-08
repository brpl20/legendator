# Legendator - Tradução de Legendas com IA

App Rails minimalista para tradução de legendas SRT.
Sem cadastro de usuários. Paga com PIX, recebe a legenda traduzida.

---

## Princípios

- **Zero cadastro** — nenhuma conta, nenhum login, nenhum email obrigatório
- **PIX como pagamento** — QR Code, paga e recebe
- **Token de acesso** — cada tradução gera um código único para recuperação
- **Markup sobre custo real** — % configurável sobre o custo da LLM
- **ruby_llm** — gem unificada com pricing embutido para 800+ modelos

---

## Fluxo do Usuário

```
1. Upload do .srt + escolhe idioma
          │
          ▼
2. Sistema estima custo (tokens estimados × preço do modelo × markup%)
          │
          ▼
3. Exibe: preço em R$, QR Code PIX, e CÓDIGO DE RECUPERAÇÃO
          │
          ▼
4. Usuário paga PIX → webhook confirma pagamento
          │
          ▼
5. Job processa tradução com ruby_llm
          │
          ▼
6. Arquivo traduzido disponível para download
```

---

## Problema da Conexão Rompida — Solução

O usuário não tem conta. Se fechar a aba, como recupera?

**Solução: Código de Recuperação (Token) — no extrato bancário**

- Na etapa 3, o sistema gera um código curto (ex: `LEG-A7X9K2`)
- Esse código aparece na tela E pode ser copiado
- Na home page há um campo "Já tem um código?" → digita e acessa a tradução
- O código é o único identificador necessário — funciona como uma "senha" da tradução
- Opcionalmente: campo de email para receber o código (não obrigatório)
- **O código vai embutido na transação PIX** via campo `solicitacaoPagador`, então aparece no extrato bancário do usuário. Mesmo que ele perca tudo, consegue recuperar olhando o próprio extrato.

```
┌─────────────────────────────────────────────┐
│  Seu código de recuperação:                 │
│                                             │
│     LEG-A7X9K2    [Copiar]                  │
│                                             │
│  Salve este código! Você vai                │
│  precisar dele para baixar sua              │
│  legenda caso feche esta página.            │
│                                             │
│  Este código também aparece no seu          │
│  extrato bancário na transação PIX.         │
│                                             │
│  Email (opcional): [____________]           │
│  (receba o código por email)                │
└─────────────────────────────────────────────┘

Extrato bancário do usuário:
┌─────────────────────────────────────────────┐
│  PIX ENVIADO  08/02  -R$ 1,50               │
│  Legendator LEG-A7X9K2                      │
│  legendator.com.br                          │
└─────────────────────────────────────────────┘
```

---

## Estrutura do Projeto

```
legendator/
├── Gemfile
├── config/
│   ├── routes.rb
│   ├── database.yml
│   └── initializers/
│       ├── ruby_llm.rb
│       └── pix.rb
├── db/migrate/
│   ├── 001_create_translations.rb
│   └── 002_create_payments.rb
├── app/
│   ├── models/
│   │   ├── translation.rb
│   │   └── payment.rb
│   ├── controllers/
│   │   ├── application_controller.rb
│   │   ├── pages_controller.rb
│   │   ├── translations_controller.rb
│   │   └── webhooks_controller.rb
│   ├── services/
│   │   ├── srt_parser.rb
│   │   ├── batch_builder.rb
│   │   ├── translator_service.rb
│   │   ├── srt_reconstructor.rb
│   │   ├── cost_calculator.rb
│   │   └── pix_service.rb
│   ├── jobs/
│   │   └── translate_subtitle_job.rb
│   └── views/
│       ├── layouts/
│       │   └── application.html.erb
│       ├── pages/
│       │   └── home.html.erb
│       └── translations/
│           ├── new.html.erb
│           ├── show.html.erb
│           └── recover.html.erb
└── public/
```

---

## 1. Setup Inicial

### Terminal
```bash
rails new legendator -d postgresql -c tailwind
cd legendator
```

### Gemfile
```ruby
source "https://rubygems.org"

ruby "3.3.0"

gem "rails", "~> 7.1"
gem "sprockets-rails"
gem "pg", "~> 1.5"
gem "puma", "~> 6.0"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "jbuilder"
gem "tzinfo-data", platforms: %i[windows jruby]
gem "bootsnap", require: false
gem "tailwindcss-rails", "~> 2.0"

# IA — interface unificada com pricing embutido
gem "ruby_llm"

# Background Jobs
gem "solid_queue"

# PIX
gem "cob_pix"  # ou integração direta com API do banco/gateway

group :development, :test do
  gem "debug", platforms: %i[mri windows]
  gem "rspec-rails", "~> 6.0"
  gem "factory_bot_rails"
end

group :development do
  gem "web-console"
end
```

### Terminal
```bash
bundle install
```

**Nota:** Sem Devise. Sem Sidekiq/Redis (usamos Solid Queue que vem com SQLite/Postgres).

---

## 2. Configuração

### config/routes.rb
```ruby
Rails.application.routes.draw do
  root "pages#home"

  resources :translations, only: [:new, :create, :show] do
    member do
      get :download
    end
  end

  # Recuperação por código
  get "recover", to: "translations#recover_form"
  post "recover", to: "translations#recover"

  # Webhook PIX
  post "webhooks/pix", to: "webhooks#pix"
end
```

### config/initializers/ruby_llm.rb
```ruby
RubyLLM.configure do |config|
  config.openai_api_key = Rails.application.credentials.dig(:openai, :api_key)
  config.anthropic_api_key = Rails.application.credentials.dig(:anthropic, :api_key)
  # Adicionar outros providers conforme necessário
end
```

### Credentials (rails credentials:edit)
```yaml
openai:
  api_key: sk-xxx

anthropic:
  api_key: sk-ant-xxx

pix:
  base_url: https://api.banco.com
  client_id: xxx
  client_secret: xxx
  chave_pix: "email@exemplo.com"

pricing:
  markup_percentage: 200  # 200% = cobra 3x o custo (custo + 200%)
```

---

## 3. Migrações

### db/migrate/001_create_translations.rb
```ruby
class CreateTranslations < ActiveRecord::Migration[7.1]
  def change
    create_table :translations do |t|
      # Identificador público (código de recuperação)
      t.string :access_token, null: false, index: { unique: true }

      # Arquivo
      t.string :original_filename, null: false
      t.string :source_language, default: "en"
      t.string :target_language, default: "pt-BR"

      # Modelo IA
      t.string :model_used, default: "gpt-4o-mini"

      # Métricas
      t.integer :subtitle_count, default: 0
      t.integer :tokens_input, default: 0
      t.integer :tokens_output, default: 0
      t.decimal :cost_ai, precision: 10, scale: 6, default: 0.0
      t.decimal :cost_user, precision: 10, scale: 2, default: 0.0

      # Status: pending_payment, paid, processing, completed, failed, expired
      t.integer :status, default: 0

      t.text :error_message
      t.float :processing_time

      # Email opcional para recuperação
      t.string :email

      t.timestamps
    end
  end
end
```

### db/migrate/002_create_payments.rb
```ruby
class CreatePayments < ActiveRecord::Migration[7.1]
  def change
    create_table :payments do |t|
      t.references :translation, null: false, foreign_key: true

      # PIX
      t.string :pix_txid, index: { unique: true }
      t.string :pix_copia_e_cola
      t.text :pix_qr_code_base64

      t.decimal :amount_brl, precision: 10, scale: 2, null: false
      t.integer :status, default: 0  # pending, confirmed, failed, refunded

      t.datetime :paid_at
      t.datetime :expires_at

      t.timestamps
    end
  end
end
```

---

## 4. Models

### app/models/translation.rb
```ruby
class Translation < ApplicationRecord
  has_one :payment, dependent: :destroy
  has_one_attached :original_file
  has_one_attached :translated_file

  enum :status, {
    pending_payment: 0,
    paid: 1,
    processing: 2,
    completed: 3,
    failed: 4,
    expired: 5
  }

  validates :original_filename, presence: true
  validates :target_language, presence: true
  validates :access_token, presence: true, uniqueness: true
  validate :validate_srt_file

  before_validation :generate_access_token, on: :create

  scope :recent, -> { order(created_at: :desc) }

  SUPPORTED_LANGUAGES = {
    "pt-BR" => "Portugues (Brasil)",
    "pt-PT" => "Portugues (Portugal)",
    "es" => "Espanol",
    "fr" => "Francais",
    "de" => "Deutsch",
    "it" => "Italiano",
    "ja" => "Japones",
    "ko" => "Coreano",
    "zh" => "Chines"
  }.freeze

  AVAILABLE_MODELS = {
    "gpt-4o-mini" => "GPT-4o Mini (rapido e barato)",
    "gpt-4o" => "GPT-4o (maxima qualidade)",
    "claude-3-haiku-20240307" => "Claude 3 Haiku (rapido)",
    "claude-sonnet-4-5-20250929" => "Claude Sonnet 4.5 (qualidade)"
  }.freeze

  def formatted_code
    # Formato: LEG-XXXXXX
    "LEG-#{access_token.upcase}"
  end

  def cost_brl
    cost_user
  end

  private

  def generate_access_token
    self.access_token ||= SecureRandom.alphanumeric(6).upcase
  end

  def validate_srt_file
    return unless original_file.attached?

    unless original_file.filename.to_s.match?(/\.srt\z/i)
      errors.add(:original_file, "deve ser um arquivo .srt")
    end

    if original_file.byte_size > 5.megabytes
      errors.add(:original_file, "deve ter no maximo 5MB")
    end
  end
end
```

### app/models/payment.rb
```ruby
class Payment < ApplicationRecord
  belongs_to :translation

  enum :status, {
    pending: 0,
    confirmed: 1,
    failed: 2,
    refunded: 3
  }

  def expired?
    expires_at.present? && expires_at < Time.current
  end
end
```

---

## 5. Services

### app/services/cost_calculator.rb
```ruby
# Usa o pricing embutido do ruby_llm para calcular custo real
# e aplica markup configurável
class CostCalculator
  def initialize(model: "gpt-4o-mini")
    @model_id = model
    @model_info = RubyLLM.models.find(model)
    @markup_percentage = Rails.application.credentials.dig(:pricing, :markup_percentage) || 200
  end

  # Estimativa ANTES de traduzir (baseada em caracteres do arquivo)
  def estimate(text_content)
    estimated_tokens = (text_content.length / 4.0).ceil
    # Input ~ tokens do texto, Output ~ mesma quantidade (tradução)
    input_tokens = estimated_tokens
    output_tokens = estimated_tokens

    calculate(input_tokens, output_tokens)
  end

  # Cálculo REAL depois de traduzir (com tokens exatos do response)
  def calculate(input_tokens, output_tokens)
    if @model_info&.input_price_per_million && @model_info&.output_price_per_million
      cost_input = input_tokens * @model_info.input_price_per_million / 1_000_000.0
      cost_output = output_tokens * @model_info.output_price_per_million / 1_000_000.0
    else
      # Fallback se pricing não disponível
      cost_input = input_tokens * 0.15 / 1_000_000.0
      cost_output = output_tokens * 0.60 / 1_000_000.0
    end

    cost_ai = cost_input + cost_output
    markup_multiplier = 1 + (@markup_percentage / 100.0)
    cost_user_usd = cost_ai * markup_multiplier

    # Converter para BRL (usar API de câmbio em produção)
    exchange_rate = 5.50
    cost_user_brl = (cost_user_usd * exchange_rate).ceil_to(2)

    # Preço mínimo: R$ 0.50 (viabilidade do PIX)
    cost_user_brl = [cost_user_brl, 0.50].max

    {
      cost_ai_usd: cost_ai.round(6),
      cost_user_brl: cost_user_brl,
      tokens_estimated: input_tokens + output_tokens,
      markup_percentage: @markup_percentage,
      model: @model_id
    }
  end
end

# Helper
class Float
  def ceil_to(decimals)
    (self * 10**decimals).ceil / 10.0**decimals
  end
end
```

### app/services/translator_service.rb
```ruby
# Usa ruby_llm para tradução — funciona com qualquer provider
class TranslatorService
  RATE_LIMIT_DELAY = 0.5

  Result = Struct.new(:translations, :total_input_tokens, :total_output_tokens, keyword_init: true)

  LANGUAGE_NAMES = {
    "pt-BR" => "portugues brasileiro",
    "pt-PT" => "portugues de Portugal",
    "es" => "espanhol",
    "fr" => "frances",
    "de" => "alemao",
    "it" => "italiano",
    "ja" => "japones",
    "ko" => "coreano",
    "zh" => "chines simplificado"
  }.freeze

  def initialize(model: "gpt-4o-mini", target_language: "pt-BR")
    @model = model
    @target_language = target_language
    @total_input_tokens = 0
    @total_output_tokens = 0
  end

  def translate_batches(batches)
    all_translations = {}

    batches.each_with_index do |batch, index|
      result = translate_single_batch(batch)
      all_translations.merge!(result)
      sleep(RATE_LIMIT_DELAY) if index < batches.size - 1
    end

    Result.new(
      translations: all_translations,
      total_input_tokens: @total_input_tokens,
      total_output_tokens: @total_output_tokens
    )
  end

  private

  def translate_single_batch(batch)
    chat = RubyLLM.chat(model: @model)
    prompt = build_prompt(batch)

    response = chat.ask(prompt)

    @total_input_tokens += response.input_tokens || 0
    @total_output_tokens += response.output_tokens || 0

    parse_response(response.content)
  end

  def build_prompt(batch)
    lang_name = LANGUAGE_NAMES[@target_language] || @target_language

    "Traduza para #{lang_name}. Mantenha formato ID|texto. " \
    "Use <br> para quebras. Responda APENAS traducoes:\n\n#{batch}"
  end

  def parse_response(response)
    translations = {}

    response.each_line do |line|
      line = line.strip
      next if line.empty? || !line.include?("|")

      id_str, text = line.split("|", 2)
      id = id_str.gsub(/\D/, "").to_i
      next if id.zero?

      translations[id] = text.strip
    end

    translations
  end
end
```

### app/services/pix_service.rb
```ruby
# Integração com API PIX do seu banco/gateway
# Exemplo genérico — adaptar para seu provider (Mercado Pago, Gerencianet, etc.)
class PixService
  def initialize
    @base_url = Rails.application.credentials.dig(:pix, :base_url)
    @client_id = Rails.application.credentials.dig(:pix, :client_id)
    @client_secret = Rails.application.credentials.dig(:pix, :client_secret)
    @chave_pix = Rails.application.credentials.dig(:pix, :chave_pix)
  end

  # Cria cobrança PIX e retorna QR Code
  def create_charge(translation)
    txid = "LEG#{translation.access_token}#{Time.current.to_i}"

    # Estrutura padrão da API PIX do Banco Central (adaptar para seu gateway)
    payload = {
      calendario: { expiracao: 3600 }, # 1 hora
      valor: { original: format("%.2f", translation.cost_brl) },
      chave: @chave_pix,

      # CAMPO QUE APARECE NO EXTRATO BANCÁRIO DO PAGADOR
      # Limite: 140 caracteres. É aqui que o código de recuperação vai.
      solicitacaoPagador: "Legendator #{translation.formatted_code} - legendator.com.br",

      infoAdicionais: [
        { nome: "Codigo", valor: translation.formatted_code }
      ]
    }

    # TODO: Implementar chamada HTTP real para API PIX
    # response = HTTP.auth("Bearer #{access_token}").post("#{@base_url}/v2/cob/#{txid}", json: payload)

    # Criar registro de pagamento
    translation.create_payment!(
      pix_txid: txid,
      pix_copia_e_cola: "PLACEHOLDER_COPIA_E_COLA",  # vem da response da API
      pix_qr_code_base64: "PLACEHOLDER_QR",            # vem da response da API
      amount_brl: translation.cost_brl,
      status: :pending,
      expires_at: 1.hour.from_now
    )
  end

  # Valida webhook de confirmação
  def confirm_payment(pix_data)
    txid = pix_data[:txid]
    payment = Payment.find_by(pix_txid: txid)
    return false unless payment

    payment.update!(status: :confirmed, paid_at: Time.current)
    payment.translation.paid!

    # Dispara job de tradução
    TranslateSubtitleJob.perform_later(payment.translation.id)
    true
  end
end
```

### app/services/srt_parser.rb
```ruby
class SrtParser
  PLACEHOLDER = "<br>"
  SRT_PATTERN = /(\d+)\n(\d{2}:\d{2}:\d{2},\d{3}\s*-->\s*\d{2}:\d{2}:\d{2},\d{3})\n(.*?)(?=\n\n\d+\n|\n*\z)/m

  Result = Struct.new(:texts, :timestamps, :subtitle_count, keyword_init: true)

  def initialize(content)
    @content = normalize(content)
  end

  def parse
    texts = {}
    timestamps = {}

    @content.scan(SRT_PATTERN).each do |id_str, timestamp, text|
      id = id_str.to_i
      texts[id] = text.strip.gsub("\n", PLACEHOLDER)
      timestamps[id] = timestamp.strip
    end

    Result.new(texts: texts, timestamps: timestamps, subtitle_count: texts.size)
  end

  private

  def normalize(content)
    content = content.sub(/\A\xEF\xBB\xBF/, "")
    content = content.encode("UTF-8", invalid: :replace, undef: :replace)
    content.gsub("\r\n", "\n").gsub("\r", "\n")
  end
end
```

### app/services/batch_builder.rb
```ruby
class BatchBuilder
  DEFAULT_MAX_SUBTITLES = 50
  DEFAULT_MAX_TOKENS = 4000

  def initialize(texts, max_subtitles: DEFAULT_MAX_SUBTITLES, max_tokens: DEFAULT_MAX_TOKENS)
    @texts = texts
    @max_subtitles = max_subtitles
    @max_tokens = max_tokens
  end

  def build
    batches = []
    current_batch = []
    current_tokens = 0

    @texts.keys.sort.each do |id|
      line = "#{id}|#{@texts[id]}"
      line_tokens = (line.length / 4.0).ceil + 1

      if current_batch.any? && (current_batch.size >= @max_subtitles || current_tokens + line_tokens > @max_tokens)
        batches << current_batch.join("\n")
        current_batch = []
        current_tokens = 0
      end

      current_batch << line
      current_tokens += line_tokens
    end

    batches << current_batch.join("\n") if current_batch.any?
    batches
  end
end
```

### app/services/srt_reconstructor.rb
```ruby
class SrtReconstructor
  PLACEHOLDER = "<br>"

  def initialize(translations, timestamps, original_texts)
    @translations = translations
    @timestamps = timestamps
    @original_texts = original_texts
  end

  def build
    blocks = []

    @timestamps.keys.sort.each do |id|
      timestamp = @timestamps[id]
      text = @translations[id] || @original_texts[id] || "[ERROR]"
      text = text.gsub(PLACEHOLDER, "\n")
      blocks << "#{id}\n#{timestamp}\n#{text}"
    end

    blocks.join("\n\n") + "\n"
  end
end
```

---

## 6. Controllers

### app/controllers/pages_controller.rb
```ruby
class PagesController < ApplicationController
  def home
  end
end
```

### app/controllers/translations_controller.rb
```ruby
class TranslationsController < ApplicationController
  def new
    @translation = Translation.new
  end

  def create
    @translation = Translation.new(translation_params)
    @translation.original_filename = params.dig(:translation, :original_file)&.original_filename

    if @translation.save
      # Estimar custo baseado no conteúdo do arquivo
      content = @translation.original_file.download.force_encoding("UTF-8")
      estimate = CostCalculator.new(model: @translation.model_used).estimate(content)
      @translation.update!(cost_user: estimate[:cost_user_brl])

      # Gerar cobrança PIX
      PixService.new.create_charge(@translation)

      redirect_to @translation
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @translation = Translation.find_by!(access_token: resolve_token(params[:id]))
  end

  def download
    translation = Translation.find_by!(access_token: resolve_token(params[:id]))

    if translation.completed? && translation.translated_file.attached?
      redirect_to rails_blob_path(translation.translated_file, disposition: "attachment")
    else
      redirect_to translation, alert: "Arquivo ainda nao esta pronto."
    end
  end

  # GET /recover
  def recover_form
  end

  # POST /recover
  def recover
    code = params[:code].to_s.strip.upcase.delete_prefix("LEG-")
    translation = Translation.find_by(access_token: code)

    if translation
      redirect_to translation
    else
      flash.now[:alert] = "Codigo nao encontrado. Verifique e tente novamente."
      render :recover_form
    end
  end

  private

  def translation_params
    params.require(:translation).permit(:original_file, :target_language, :model_used, :email)
  end

  # Permite acessar tanto por ID numérico quanto por access_token
  def resolve_token(param)
    if param.match?(/\A\d+\z/)
      Translation.find(param).access_token
    else
      param
    end
  end
end
```

### app/controllers/webhooks_controller.rb
```ruby
class WebhooksController < ApplicationController
  skip_forgery_protection

  def pix
    # Validar autenticidade do webhook (certificado mTLS ou assinatura)
    pix_data = params.permit(:txid, :valor, :horario).to_h.symbolize_keys

    if PixService.new.confirm_payment(pix_data)
      head :ok
    else
      head :not_found
    end
  end
end
```

---

## 7. Job

### app/jobs/translate_subtitle_job.rb
```ruby
class TranslateSubtitleJob < ApplicationJob
  queue_as :default

  def perform(translation_id)
    translation = Translation.find(translation_id)
    translation.processing!

    start_time = Time.current
    content = translation.original_file.download.force_encoding("UTF-8")

    # 1. Parse
    parsed = SrtParser.new(content).parse

    if parsed.texts.empty?
      translation.update!(status: :failed, error_message: "Nenhuma legenda encontrada no arquivo")
      return
    end

    # 2. Batch
    batches = BatchBuilder.new(parsed.texts).build

    # 3. Traduzir com ruby_llm
    translator = TranslatorService.new(
      model: translation.model_used,
      target_language: translation.target_language
    )

    result = translator.translate_batches(batches)

    # 4. Reconstruir SRT
    srt_content = SrtReconstructor.new(
      result.translations,
      parsed.timestamps,
      parsed.texts
    ).build

    # 5. Calcular custo REAL (com tokens exatos)
    costs = CostCalculator.new(model: translation.model_used)
      .calculate(result.total_input_tokens, result.total_output_tokens)

    # 6. Salvar arquivo traduzido
    filename = translation.original_filename.sub(/\.srt\z/i, "_#{translation.target_language}.srt")
    translation.translated_file.attach(
      io: StringIO.new(srt_content.encode("UTF-8")),
      filename: filename,
      content_type: "text/plain"
    )

    # 7. Atualizar registro
    translation.update!(
      status: :completed,
      subtitle_count: parsed.subtitle_count,
      tokens_input: result.total_input_tokens,
      tokens_output: result.total_output_tokens,
      cost_ai: costs[:cost_ai_usd],
      cost_user: costs[:cost_user_brl],
      processing_time: (Time.current - start_time).to_f
    )

  rescue => e
    translation.update!(status: :failed, error_message: e.message)
    Rails.logger.error "[Translation ##{translation_id}] ERRO: #{e.message}"
  end
end
```

---

## 8. Views

### app/views/pages/home.html.erb
```erb
<div style="text-align: center; padding: 4rem 0;">

  <h1 class="fade-up" style="font-size: 3.5rem; font-weight: 700; line-height: 1.1; margin-bottom: 1.5rem;">
    Traduza legendas<br>
    <span style="color: var(--color-accent-light);">em segundos</span>
  </h1>

  <p class="fade-up fade-up-delay-1" style="color: var(--color-text-muted); font-size: 1.15rem; max-width: 520px; margin: 0 auto 2.5rem; line-height: 1.6;">
    Faca upload do seu arquivo SRT e receba a traducao em qualquer idioma.
    Sem cadastro. Pague com PIX. A partir de R$ 0,50.
  </p>

  <div class="fade-up fade-up-delay-2" style="display: flex; gap: 1rem; justify-content: center; flex-wrap: wrap;">
    <a href="/translations/new" class="btn-primary">Traduzir Agora</a>
    <a href="/recover" class="btn-secondary">Ja tenho um codigo</a>
  </div>

  <!-- COMO FUNCIONA -->
  <div style="margin-top: 6rem; display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.5rem;">
    <div class="card">
      <h3 style="font-weight: 600; margin-bottom: 0.5rem;">1. Upload</h3>
      <p style="color: var(--color-text-muted); font-size: 0.9rem;">
        Envie seu arquivo .srt e escolha o idioma.
      </p>
    </div>
    <div class="card">
      <h3 style="font-weight: 600; margin-bottom: 0.5rem;">2. Pague com PIX</h3>
      <p style="color: var(--color-text-muted); font-size: 0.9rem;">
        Escaneie o QR Code. Confirmacao instantanea.
      </p>
    </div>
    <div class="card">
      <h3 style="font-weight: 600; margin-bottom: 0.5rem;">3. Download</h3>
      <p style="color: var(--color-text-muted); font-size: 0.9rem;">
        Baixe o SRT traduzido pronto para usar.
      </p>
    </div>
  </div>
</div>
```

### app/views/translations/new.html.erb
```erb
<div style="max-width: 620px; margin: 2rem auto;">

  <h1 style="font-size: 1.75rem; font-weight: 700; margin-bottom: 2rem;">
    Traduzir Legenda
  </h1>

  <%= form_with(model: @translation, url: translations_path, html: { multipart: true }) do |f| %>

    <% if @translation.errors.any? %>
      <div class="flash-alert" style="margin-bottom: 1.5rem;">
        <% @translation.errors.full_messages.each do |msg| %>
          <p><%= msg %></p>
        <% end %>
      </div>
    <% end %>

    <!-- UPLOAD -->
    <div class="upload-zone" id="upload-zone" style="margin-bottom: 1.5rem;">
      <p style="font-weight: 600;">Arraste seu arquivo .srt aqui</p>
      <p style="color: var(--color-text-muted); font-size: 0.85rem;">ou clique para selecionar (maximo 5MB)</p>
      <%= f.file_field :original_file, accept: ".srt", class: "form-input", style: "margin-top: 1rem;" %>
    </div>

    <!-- IDIOMA -->
    <div style="margin-bottom: 1.5rem;">
      <label style="display: block; font-weight: 600; margin-bottom: 0.5rem;">Idioma de destino</label>
      <%= f.select :target_language,
        Translation::SUPPORTED_LANGUAGES.map { |k, v| [v, k] },
        {}, class: "form-input" %>
    </div>

    <!-- MODELO -->
    <div style="margin-bottom: 1.5rem;">
      <label style="display: block; font-weight: 600; margin-bottom: 0.5rem;">Modelo IA</label>
      <%= f.select :model_used,
        Translation::AVAILABLE_MODELS.map { |k, v| [v, k] },
        {}, class: "form-input" %>
    </div>

    <!-- EMAIL OPCIONAL -->
    <div style="margin-bottom: 2rem;">
      <label style="display: block; font-weight: 600; margin-bottom: 0.5rem;">
        Email (opcional)
      </label>
      <%= f.email_field :email, placeholder: "Para receber o codigo de recuperacao",
        class: "form-input" %>
      <p style="color: var(--color-text-muted); font-size: 0.8rem; margin-top: 0.25rem;">
        Nao usamos para nada alem de enviar seu codigo.
      </p>
    </div>

    <%= f.submit "Continuar para pagamento", class: "btn-primary",
      style: "width: 100%; justify-content: center;" %>

  <% end %>
</div>
```

### app/views/translations/show.html.erb
```erb
<div style="max-width: 620px; margin: 2rem auto;">

  <!-- CODIGO DE RECUPERACAO (sempre visivel) -->
  <div class="card" style="text-align: center; margin-bottom: 2rem; border-color: var(--color-accent);">
    <p style="color: var(--color-text-muted); font-size: 0.85rem; margin-bottom: 0.5rem;">
      Seu codigo de recuperacao
    </p>
    <p class="font-mono" style="font-size: 1.75rem; font-weight: 700; letter-spacing: 0.1em; color: var(--color-accent-light);">
      <%= @translation.formatted_code %>
    </p>
    <p style="color: var(--color-text-muted); font-size: 0.8rem; margin-top: 0.5rem;">
      Este codigo tambem aparece no seu extrato bancario apos o pagamento PIX.
    </p>
  </div>

  <!-- STATUS -->
  <div class="card" style="text-align: center; margin-bottom: 2rem;">
    <% case @translation.status %>

    <% when "pending_payment" %>
      <h2 style="font-weight: 700; margin-bottom: 0.5rem;">Aguardando Pagamento</h2>
      <p style="color: var(--color-text-muted); margin-bottom: 1rem;">
        Valor: <span class="font-mono" style="color: var(--color-success); font-size: 1.25rem;">
          R$ <%= format("%.2f", @translation.cost_brl) %>
        </span>
      </p>

      <% if @translation.payment&.pix_qr_code_base64.present? %>
        <div style="margin: 1.5rem auto; max-width: 250px;">
          <img src="data:image/png;base64,<%= @translation.payment.pix_qr_code_base64 %>"
               style="width: 100%; border-radius: 8px;" alt="QR Code PIX">
        </div>
      <% end %>

      <% if @translation.payment&.pix_copia_e_cola.present? %>
        <div style="margin-top: 1rem;">
          <label style="font-size: 0.8rem; color: var(--color-text-muted);">PIX Copia e Cola:</label>
          <input type="text" value="<%= @translation.payment.pix_copia_e_cola %>"
                 readonly class="form-input font-mono" style="font-size: 0.75rem; margin-top: 0.25rem;">
        </div>
      <% end %>

    <% when "paid", "processing" %>
      <h2 style="font-weight: 700; margin-bottom: 0.5rem;">Traduzindo...</h2>
      <p style="color: var(--color-text-muted);">Pagamento confirmado. A IA esta processando suas legendas.</p>
      <div class="progress-bar" style="margin-top: 1rem;">
        <div class="progress-fill pulse-dot" style="width: 60%;"></div>
      </div>

    <% when "completed" %>
      <h2 style="font-weight: 700; margin-bottom: 1rem;">Pronto!</h2>
      <a href="<%= download_translation_path(@translation) %>" class="btn-primary">
        Baixar Legenda Traduzida
      </a>

    <% when "failed" %>
      <h2 style="font-weight: 700; margin-bottom: 0.5rem;">Erro</h2>
      <p style="color: var(--color-danger);"><%= @translation.error_message %></p>

    <% end %>
  </div>

  <!-- AUTO REFRESH -->
  <% if @translation.pending_payment? || @translation.paid? || @translation.processing? %>
    <meta http-equiv="refresh" content="5">
  <% end %>

  <div style="text-align: center; margin-top: 2rem;">
    <a href="/translations/new" class="btn-secondary">Traduzir outra</a>
  </div>
</div>
```

### app/views/translations/recover_form.html.erb
```erb
<div style="max-width: 420px; margin: 4rem auto; text-align: center;">

  <h1 style="font-size: 1.75rem; font-weight: 700; margin-bottom: 0.5rem;">
    Recuperar Traducao
  </h1>
  <p style="color: var(--color-text-muted); margin-bottom: 2rem;">
    Digite o codigo que voce recebeu ao fazer a traducao.
  </p>

  <% if flash[:alert] %>
    <div class="flash-alert"><%= flash[:alert] %></div>
  <% end %>

  <%= form_with url: recover_path, method: :post do |f| %>
    <%= f.text_field :code, placeholder: "LEG-XXXXXX",
      class: "form-input font-mono", style: "text-align: center; font-size: 1.25rem; letter-spacing: 0.1em; margin-bottom: 1.5rem;" %>
    <%= f.submit "Buscar", class: "btn-primary", style: "width: 100%; justify-content: center;" %>
  <% end %>
</div>
```

---

## 9. Resumo da Arquitetura Simplificada

```
Visitante faz upload (.srt) — SEM CADASTRO
       |
       v
TranslationsController#create
       |
       ├── Salva arquivo (ActiveStorage)
       ├── Cria Translation (status: pending_payment, access_token: LEG-XXXXXX)
       ├── Estima custo (ruby_llm pricing + markup%)
       └── Gera cobranca PIX (PixService)
              |
              v
       Tela: QR Code PIX + Codigo de Recuperacao
              |
              v
       Webhook PIX confirma pagamento
              |
              v
       TranslateSubtitleJob
              |
              ├── SrtParser        → extrai textos + timestamps
              ├── BatchBuilder     → agrupa em batches
              ├── TranslatorService → ruby_llm (qualquer provider)
              ├── SrtReconstructor → remonta SRT traduzido
              └── CostCalculator   → custo real + markup%
                     |
                     v
              Translation (status: completed)
              Visitante baixa arquivo traduzido
```

---

## 10. O Que Foi Removido vs Plano Anterior

| Antes                    | Agora                        |
|--------------------------|------------------------------|
| Devise (users, login)    | Nenhum cadastro              |
| Stripe                   | PIX nativo                   |
| ruby-openai              | ruby_llm (multi-provider)    |
| Sidekiq + Redis          | Solid Queue (zero deps)      |
| Dashboard do usuario     | Codigo de recuperacao         |
| Historico de traducoes    | Acesso unico por token       |
| API Keys model           | Removido                     |
| charlock_holmes           | Removido (UTF-8 simples)     |
| Kaminari (paginacao)      | Removido                     |

---

## 11. Deploy Checklist

```bash
rails new legendator -d postgresql -c tailwind
cd legendator
# Copiar Gemfile acima
bundle install
# Copiar migrações, models, services, controllers, views
rails db:create db:migrate
rails active_storage:install && rails db:migrate
# Configurar Solid Queue
bin/rails generate solid_queue:install
# Credenciais
EDITOR="code --wait" rails credentials:edit
# Rodar
bin/dev
```

---

## 12. Decisoes Pendentes

1. **Gateway PIX**: Qual usar? Opcoes:
   - Mercado Pago (mais facil, tem SDK Ruby)
   - Gerencianet/EfiPay (API PIX nativa)
   - Banco direto (mais complexo, mais barato)

2. **Valor minimo**: R$ 0,50 faz sentido como minimo? (custo de transacao PIX)

3. **Expiracao**: Translations sem pagamento expiram em quanto tempo? (sugestao: 1 hora)

4. **Email**: Implementar envio de email com o codigo? (ActionMailer simples)

5. **Rate limit**: Limitar quantas traducoes por IP por hora? (para evitar abuse)
