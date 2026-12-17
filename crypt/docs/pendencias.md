# Pendências

Situação em 17/12/2026: fora os itens abaixo, 6.000 casos aleatórios sem divergência
(senhas de 0 a 20 caracteres em `Encrypt2` e de 0 a 55 em `Encrypt1`).

## 1. Senhas que começam com `#`  (anotado, não será tratado)

**Decisão de 17/12/2026:** este projeto não usa senhas iniciadas por `#`, então a diferença fica
registrada e não será reproduzida. Não cadastre senha começando com `#` usando a DLL nova.

Com `testa.ps1 -Cerquilha` todas as divergências têm senha iniciada por `#`, e alguns lotes caem
(`EAccessViolation` ou `EConvertError` no comparador).

Hipótese, da análise estática: se o texto começa com `#`, a original chama a rotina em
`0x0040BFE0` (desempacota `#NN`) e depois **não** empacota a saída. As quedas viriam de a original
tratar como `#NN` um texto que não é.

## 2. Faixa dos bytes aleatórios de `Encrypt1`  (resolvido em 17/12/2026)

Medido com o modo `faixa` do comparador: 70.500 amostras da original, mínimo 55 e máximo 125
em todas (71 valores possíveis). A DLL nova usa `55 + Random(71)`.

Os valores extremos (55 e 125) aparecem na original com cerca de metade da frequência dos
demais, o que sugere um arredondamento na geração (`Round(Random * 70) + 55` daria exatamente
isso). A distribuição exata não é reproduzível de qualquer forma (semente = hora do sistema)
e não muda o formato; a faixa é o que importa.

## 3. Queda após muitas chamadas  (resolvido em 17/12/2026)

Um único processo com 2.000 casos (4.000 chamadas), sem senhas iniciadas por `#`, terminou
sem queda. Era o item 1. O `testa.ps1` continua usando um processo por lote por precaução.

## 4. Textos longos  (resolvido em 17/12/2026)

A original trunca a entrada do `Encrypt2` assim: se `Value + '~*~' + FloatToStr(Key)` passar
de 64 caracteres, corta em 63 (64 é mantido; 65 ou mais vira 63). Medido com Value de 40 a 62
caracteres. Reproduzido na DLL nova; senhas de até 55 caracteres sem divergência.

## 5. Validação com o servidor

Em 17/12/2026, o console (jvcs.exe) rodou com a DLL nova contra o servidor real e o login foi
aceito ("User accepted") - Encrypt2 validado de ponta a ponta. Ainda falta o Encrypt1:
ele só se valida trocando uma senha de teste. Sem a `ServerCrypt.dll`, é a única prova
disponível para ele.
