# 09 - Views

## Layout (app/views/layouts/application.html.erb)
- [ ] Tailwind CSS carregando
- [ ] CSS custom vars (--color-accent, --color-text-muted, etc)
- [ ] Classes: btn-primary, btn-secondary, card, form-input, font-mono
- [ ] Flash messages (alert/notice)

## Home (app/views/pages/home.html.erb)
- [ ] Título: "Traduza legendas em segundos"
- [ ] Subtítulo com proposta de valor (sem cadastro, PIX, a partir de R$ 0,50)
- [ ] Botão "Traduzir Agora" → /translations/new
- [ ] Botão "Já tenho um código" → /recover
- [ ] Seção "Como funciona" com 3 cards (Upload, PIX, Download)

## Form (app/views/translations/new.html.erb)
- [ ] Upload zone para arquivo .srt (aceita drag & drop idealmente)
- [ ] File input com accept=".srt"
- [ ] Select de idioma destino (SUPPORTED_LANGUAGES)
- [ ] Select de modelo IA (AVAILABLE_MODELS)
- [ ] Campo email opcional
- [ ] Exibição de erros de validação
- [ ] Submit: "Continuar para pagamento"

## Show (app/views/translations/show.html.erb)
- [ ] Card com código de recuperação (LEG-XXXXXX) — sempre visível
- [ ] Mensagem sobre código no extrato bancário
- [ ] Estado `pending_payment`: valor R$, QR Code PIX, Copia e Cola
- [ ] Estado `paid/processing`: mensagem "Traduzindo..." com progress bar
- [ ] Estado `completed`: botão "Baixar Legenda Traduzida"
- [ ] Estado `failed`: mensagem de erro
- [ ] Auto refresh (meta http-equiv) a cada 5s nos estados intermediários
- [ ] Link "Traduzir outra"

## Recover (app/views/translations/recover_form.html.erb)
- [ ] Título: "Recuperar Tradução"
- [ ] Instrução: "Digite o código que você recebeu"
- [ ] Input text centralizado, placeholder "LEG-XXXXXX"
- [ ] Flash de erro se código não encontrado
- [ ] Botão "Buscar"
