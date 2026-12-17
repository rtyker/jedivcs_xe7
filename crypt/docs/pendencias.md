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

## 2. Faixa dos bytes aleatórios de `Encrypt1`

O código novo usa `Random(256)`. A análise indica `Random(n) + 55`, sem dizer o valor de `n`.

Próximo passo: decodificar muitas saídas da original e registrar o menor e o maior byte do
preenchimento.

## 3. Queda após muitas chamadas

Num protótipo, a original derrubou o processo depois de cerca de 130 chamadas. Pode ter sido o
item 1 (senhas aleatórias incluíam `#`). Por precaução `testa.ps1` usa um processo por lote.

Próximo passo: rodar um lote único grande, sem senhas iniciadas por `#`.

## 4. Textos longos

`Encrypt2` com senha grande pode passar dos 255 caracteres da `ShortString` na saída
empacotada. Testado só até 20 caracteres de senha.

## 5. Validação com o servidor

Falta um login real usando a DLL nova. Sem a `ServerCrypt.dll`, essa é a única prova de ponta a
ponta. O `Encrypt1` só se valida trocando uma senha de teste.
