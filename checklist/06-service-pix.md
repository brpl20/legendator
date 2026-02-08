# 06 - Service: PIX

## Decisão Pendente
- [ ] Escolher gateway PIX (Mercado Pago / Gerencianet-EfiPay / banco direto)
- [ ] Definir valor mínimo de transação (sugestão: R$ 0,50)
- [ ] Definir tempo de expiração da cobrança (sugestão: 1 hora)

## PixService (app/services/pix_service.rb)
- [ ] Lê credentials: `base_url`, `client_id`, `client_secret`, `chave_pix`
- [ ] Método `create_charge(translation)`:
  - [ ] Gera `txid` único
  - [ ] Monta payload com `calendario.expiracao`, `valor.original`, `chave`
  - [ ] Campo `solicitacaoPagador`: "Legendator LEG-XXXXXX - legendator.com.br" (aparece no extrato)
  - [ ] Faz chamada HTTP para API PIX do gateway
  - [ ] Cria registro `Payment` com QR Code, copia-e-cola, etc
  - [ ] Retorna payment criado
- [ ] Método `confirm_payment(pix_data)`:
  - [ ] Encontra Payment pelo `txid`
  - [ ] Atualiza status para `confirmed`
  - [ ] Atualiza Translation para `paid`
  - [ ] Dispara `TranslateSubtitleJob`
  - [ ] Retorna true/false
- [ ] Implementar autenticação OAuth2 com o gateway (se aplicável)
- [ ] Testar: cobrança é criada com dados corretos
- [ ] Testar: confirmação dispara job de tradução
