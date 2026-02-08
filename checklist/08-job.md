# 08 - Background Job

## TranslateSubtitleJob (app/jobs/translate_subtitle_job.rb)
- [ ] `queue_as :default`
- [ ] Busca Translation por ID
- [ ] Seta status `processing`
- [ ] Marca `start_time`

### Pipeline de tradução
- [ ] 1. `SrtParser` → extrai texts + timestamps do arquivo original
- [ ] 2. Verifica se texts não está vazio (fail se vazio)
- [ ] 3. `BatchBuilder` → agrupa em batches
- [ ] 4. `TranslatorService` → traduz todos os batches via ruby_llm
- [ ] 5. `SrtReconstructor` → remonta SRT com traduções + timestamps originais
- [ ] 6. `CostCalculator.calculate` → custo real com tokens exatos

### Salvamento
- [ ] Attach `translated_file` via ActiveStorage (nome: `original_pt-BR.srt`)
- [ ] Update Translation: status completed, subtitle_count, tokens, costs, processing_time

### Error handling
- [ ] `rescue => e` → seta status `failed` com `error_message`
- [ ] Log do erro: `Rails.logger.error`

### Verificações
- [ ] Job roda via Solid Queue
- [ ] Arquivo traduzido é gerado corretamente
- [ ] Status muda: paid → processing → completed
- [ ] Em caso de erro: status muda para failed com mensagem
