# 04 - Services: SRT (Parser, Batch, Reconstructor)

## SrtParser (app/services/srt_parser.rb)
- [ ] Regex `SRT_PATTERN` para capturar id, timestamp e texto
- [ ] Normaliza encoding (remove BOM, converte para UTF-8)
- [ ] Normaliza line endings (\r\n → \n)
- [ ] Substitui quebras de linha internas por `<br>`
- [ ] Retorna Struct com `texts`, `timestamps`, `subtitle_count`
- [ ] Testar com arquivo SRT real

## BatchBuilder (app/services/batch_builder.rb)
- [ ] Agrupa legendas em batches (max 50 legendas ou ~4000 tokens)
- [ ] Formato de cada linha: `id|texto`
- [ ] Não corta uma legenda no meio
- [ ] Testar: arquivo com 200 legendas gera ~4 batches

## SrtReconstructor (app/services/srt_reconstructor.rb)
- [ ] Reconstrói SRT a partir de traduções + timestamps originais
- [ ] Substitui `<br>` de volta para `\n`
- [ ] Se tradução faltando, usa texto original
- [ ] Formato de saída: `id\ntimestamp\ntexto\n\n`
- [ ] Testar: SRT reconstruído é válido em player de vídeo
