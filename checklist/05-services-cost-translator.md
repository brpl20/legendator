# 05 - Services: CostCalculator e TranslatorService

## CostCalculator (app/services/cost_calculator.rb)
- [ ] Usa `RubyLLM.models.find(model)` para obter pricing real
- [ ] Método `estimate(text_content)` — estimativa antes de traduzir (chars / 4 = tokens aprox)
- [ ] Método `calculate(input_tokens, output_tokens)` — custo real pós-tradução
- [ ] Aplica markup configurável (credentials `pricing.markup_percentage`)
- [ ] Converte USD → BRL (taxa de câmbio — usar API em produção)
- [ ] Preço mínimo: R$ 0,50
- [ ] Fallback de pricing caso modelo não encontrado
- [ ] Testar: `estimate("texto longo")` retorna hash com `cost_user_brl`

## TranslatorService (app/services/translator_service.rb)
- [ ] Usa `RubyLLM.chat(model: @model)` para criar chat
- [ ] Prompt: "Traduza para {idioma}. Mantenha formato ID|texto. Use <br> para quebras."
- [ ] Rate limit: `sleep(0.5)` entre batches
- [ ] Acumula `input_tokens` e `output_tokens` de cada response
- [ ] Parse da resposta: extrai `id|texto` de cada linha
- [ ] Retorna Struct com `translations`, `total_input_tokens`, `total_output_tokens`
- [ ] Testar: traduz batch simples com modelo real
- [ ] Testar: lida com resposta mal formatada sem crashar
