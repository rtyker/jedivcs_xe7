# Criptografia de senha do JEDI VCS

Objetivo: substituir a `FVCSCrypt.dll` original (sem código-fonte) por uma compilada por nós,
com a mesma saída.

## Arquivos

| Caminho | Conteúdo |
|---|---|
| `FVCSCrypt.dll` | DLL original. É a referência e a que os clientes usam. **Não sobrescrever.** |
| `JVCSCrypt.pas` | Carga e chamada da DLL pelos clientes |
| `ServerCryptInt.pas` | Interface da `ServerCrypt.dll`, do servidor |
| `dll/` | Projeto da DLL nova (`FVCSCrypt.dproj`) |
| `teste/` | Comparador entre a original e a nova (`CryptTest.dproj`) |
| `docs/algoritmo.md` | Especificação |
| `docs/pendencias.md` | O que falta e o próximo passo |

## Compilar e testar

```powershell
.\crypt\testa.ps1              # compila os dois e compara
.\crypt\testa.ps1 -Cerquilha   # inclui senhas iniciadas por # (fora do escopo, ver pendencias)
```

O comparador (`crypt\teste\CryptTest.dpr`) também aceita:
`CryptTest <original.dll> <nova.dll> <semente> [casos] faixa` (mede a faixa do preenchimento
da `Encrypt1`), `... caso <n> [<chave>]` (trunca o `Encrypt2` com Value de `n` caracteres) e
`... normal <maxlen>` (senha do `Encrypt2` até `maxlen`, padrão 20).

A DLL nova sai em `compilados\crypt`. O detalhe das divergências fica em
`compilados\crypt\comparacao.log`.

## Como trabalhar

1. Escolher um item de `docs/pendencias.md`.
2. Confirmar o comportamento na DLL original antes de mudar o código.
3. Alterar `dll/FVCSCryptCore.pas` e rodar `testa.ps1`.
4. Atualizar os documentos, separando o observado do suposto.

Só trocar a DLL dos clientes quando as pendências estiverem fechadas e o login tiver sido
testado contra o servidor real.
