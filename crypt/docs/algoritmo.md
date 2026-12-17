# Algoritmo da FVCSCrypt.dll

Origem: análise estática (Ghidra) e testes anteriores, guardados em
`..\..\..\jedivcs_source_antigo\reverse` (fora deste repositório). A coluna "Situação" diz o que
o comparador deste projeto confirma.

**DLL original:** 63.488 bytes, SHA-256 `3efc867a21b50055f345f880bda8e3db3766f4f749a73ae08e80e4ec4dd35d6f`,
compilada em Delphi.

## Exportações

Convenção `register` (padrão do Delphi), strings `ShortString`:

```pascal
function fvcs_Encrypt1(Value: ShortString): ShortString;                  // gravar senha
function fvcs_Encrypt2(Value: ShortString; Key: TDateTime): ShortString;  // login
```

O cliente chama `Encrypt2` com `Key - 1/86400` (um segundo a menos), em `JVCSCrypt.pas`.
É um contorno antigo (#1186) do lado do cliente e não faz parte da DLL.

## Texto de entrada

| Função | Montagem | Situação |
|---|---|---|
| `Encrypt2` | `Value + '~*~' + FloatToStr(Key)`; se passar de 64 caracteres, corta em 63 | confirmado |
| `Encrypt1` | até 50 caracteres de `Value`; se tiver menos de 47, acrescenta `'~#~'`; completa até 50 com bytes aleatórios de 55 a 125 | confirmado |

`FloatToStr` usa o separador decimal do Windows. Cliente e servidor precisam concordar.

## Transformação

Três passes, nesta ordem:

1. **Caesar:** `v := byte + 7; if v > $FF then v := v - $FF`. Usa `$FF` e não `$100`: os bytes
   0 e 255 produzem o mesmo resultado (7).
2. **Inversão** da string.
3. **XOR** cíclico com `'bdhj?<.z'`.

A saída é texto: cada byte vira `'#'` seguido do número decimal (`#94#87...`).

## Aleatoriedade

A análise indica `Randomize` e `Random` do Delphi, com semente tirada da hora do sistema.
Por isso `Encrypt1` dá um resultado diferente a cada chamada, e o comparador confere só o
tamanho e a parte fixa. A faixa do preenchimento foi medida em 55..125 (ver `pendencias.md`).
Se o servidor apenas compara textos cifrados (`fvcs_CryptCompare`), como a análise supõe, o
preenchimento é tratado por ele. Não confirmado.

## Servidor

A `ServerCrypt.dll` exporta `fvcs_CryptGetVersion` (o cliente espera 101), `fvcs_CryptCompare`,
`fvcs_SrvEnCrypt` e `fvcs_SrvDeCrypt`. Não temos essa DLL.
