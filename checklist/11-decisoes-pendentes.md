# 11 - Decisões Pendentes

Itens que precisam ser decididos antes ou durante a implementação.

## Gateway PIX
- [ ] Decidir qual gateway usar:
  - Mercado Pago (mais fácil, tem SDK Ruby)
  - Gerencianet/EfiPay (API PIX nativa)
  - Banco direto (mais complexo, mais barato)
- [ ] Criar conta e obter credenciais
- [ ] Configurar webhook no painel do gateway

## Pricing
- [ ] Confirmar valor mínimo: R$ 0,50
- [ ] Confirmar markup: 200% (cobra 3x o custo da IA)
- [ ] Definir taxa de câmbio: fixa (5.50) ou API em tempo real?

## Expiração
- [ ] Translations sem pagamento expiram em quanto tempo? (sugestão: 1 hora)
- [ ] Implementar job de limpeza de translations expiradas?

## Email (opcional)
- [ ] Implementar ActionMailer para enviar código de recuperação?
- [ ] Qual serviço de email usar? (SendGrid, Mailgun, etc)

## Rate Limiting
- [ ] Limitar quantas traduções por IP por hora?
- [ ] Gem `rack-attack` ou solução manual?

## Modelos IA
- [ ] Quais modelos disponibilizar inicialmente?
- [ ] Permitir que o usuário escolha ou usar sempre o mais barato?
