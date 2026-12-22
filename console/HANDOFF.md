# Handoff: cliente de console (JEDI VCS XE7)

Documento central do console. Situação em 21/12/2026.
Visão geral do port: `..\HANDOFF.md`. Planos detalhados e histórico: `IMPROVEMENTS_PLAN.md` e
`IMPROVEMENTS_PLAN_2.md`.

## Objetivo

Portar o cliente de console (`jvcs.exe`) do JEDI VCS para Delphi XE7, somente Windows.

O console é um cliente puro: **não abre banco de dados e não usa FireDAC**. Ele conversa com o
servidor pelo protocolo JVCS, usando as units compartilhadas de `common\`. Acesso a banco pertence ao
servidor (`server\`, Oracle via FireDAC), não ao console.

As regras de trabalho do projeto (responder em português, testar antes de afirmar, commit só quando
pedido, PowerShell com caminhos absolutos, `try/finally` + `FreeAndNil`) estão no `..\HANDOFF.md`.

## Como compilar e testar

```powershell
.\compila.ps1 -Dproj console\jvcs.dproj                  # Debug (padrão)
.\compila.ps1 -Dproj console\jvcs.dproj -Config Release  # Release
.\console\tests\testa.ps1                                # testes que não precisam de servidor
```

- Saída em `compilados\`; log em `compilados\build.log`.
- `console\tests\testa.ps1` compila `ConsoleTests.dpr` e executa os testes puros (sem servidor).
- Para executar o `jvcs.exe` contra um servidor é preciso de um `.env` (ver Armadilhas).

## Estado atual

| Item | Situação |
|---|---|
| Build Debug/Release | compila no XE7 |
| Testes sem servidor | 10.837 verificações sem falha (21/12/2026) |
| Uso contra servidor | conecta e autentica; **15/25 comandos validados** (21/12/2026) |
| Banco de dados | não usa FireDAC nem units de banco (correto: acesso a banco é do servidor) |
| Units compartilhadas | console e clientes usam uma só cópia em `common\` (commit `7c9dc65`) |
| `BRANCHING` | não definido em `jvcs.dproj` (só `WINDOWS`); os trechos de branch ficam fora do build |

Diretivas do console em `COMPOPT.INC`: `JVCSCONSOLECLIENT` e `NOFORMS` (sem VCL forms).

## Pendências

### Decisões do usuário (seção do `IMPROVEMENTS_PLAN_2.md`)

| # | Questão | Situação |
|---|---|---|
| 1 | Existe servidor e projeto descartável para testes? | **SIM** (21/12/2026): Oracle Docker `oracle_jedi_vcs` + projeto ID 84 `teste_jvcs_regressao_20261222_012708` — Fase 0 desbloqueada |
| 2 | Erro de sintaxe e falhas dentro de `input` terminam com código 0. Mudar para erro? | mantido o comportamento atual |
| 3 | `-help` deve funcionar sem servidor? | mantido |
| 4 | `BRANCHING` pode ser removido? | mantido |
| 5 | Após `syncproject`, o projeto aberto na sessão é esquecido. Manter ou restaurar? | mantido |

### TODO no código

`console\jvcs.dpr`:

| Linha | Pendência |
|---|---|
| 124 | `syncproject` deveria considerar arquivo checked out/writeable quando a data do arquivo é mais nova que a do archive |
| 522 | `SetVCSReadOnlyFile` ainda lê Registry; deveria usar propriedades do servidor (>= 2.50) |
| 952 | criar parâmetro novo para `checkin`; hoje arquivo não alterado continua travado e gera `SModuleNotChanged` |
| 2192 | refatorar o sync e eliminar `TJVCSGetCheckoutModule` (membros já vêm em `LatestRevision`) |
| 2207 | manter os filemembers do módulo juntos; com prompt dá para sincronizar só o `.pas` e deixar o `.dfm` |
| 3085 | marcador de onde inserir novos comandos (não é tarefa) |

Units compartilhadas usadas pelo console:

| Arquivo:linha | Pendência |
|---|---|
| `common\JVCSClientFunctions.pas:629` | adaptar `ConfigStorage` para o console e parar de ler Registry direto |
| `common\JVCSClientObjBase.pas:10` | dividir o pacote FVCSClient em dois, separando o que exige VCL |
| `common\JVCSClientObjBase.pas:11` | regenerar `FVCSClientObj` sem forms de logging/input |
| `common\JVCSClientObjBase.pas:12` | AVs intermitentes em `WaitForAnswer`; difícil de reproduzir |
| `common\JVCSClientObjBase.pas:211` | após 2.40, permitir outros tipos de compressão além de ZIP/AbZipper |

As ocorrências `TODO` em `common\JVCSClientObj.pas` (5564, 5613, 5678, 5725) são nomes de mensagens
do protocolo (`GET_TODO_FILTER`, `ADD_UPDATE_TODO_ENTRIES`, ...), não pendências.

### Bloqueado por servidor/projeto de teste

- ~~Fase 0 do plano 2 (rede de segurança e regressão por comando)~~ **CONCLUÍDA** (21/12/2026)
- ~~1.6 e 2.2 (tempo limite e espera da resposta)~~ **CONCLUÍDA** (21/12/2026) — `CBroker.WaitForAnswer` com timeout dinâmico
- ~~1.17 (`SetVCSReadOnlyFile`)~~ **CONCLUÍDA** (21/12/2026) — unificada com `GetAlwaysWritableFileTypes`, registry removido
- ~~2.1 (busca por módulo)~~ **CONCLUÍDA** (21/12/2026) — lookup O(1) com arrays simples em `internSyncOneProject`
- ~~3.1 (blocos `with`)~~ **CONCLUÍDA** (21/12/2026) — 42 blocos `with` substituídos por variáveis locais
- ~~3.2 (UTC time functions)~~ **CONCLUÍDA** (22/12/2026) — `TFile.GetLastWriteTimeUtc`/`SetLastWriteTimeUtc` via System.IOUtils
- ~~3.3 (generics)~~ **CONCLUÍDA** (22/12/2026) — `TList<Integer>`, `TDictionary<K,V>` substituindo `TList` com ponteiros
- ~~3.5 (parsing unificado)~~ **CONCLUÍDA** (22/12/2026) — `TSyncOptions` + `ParseSyncOptions` centralizando parsing de sync
- 3.6, 3.7, 3.8, 3.12 (refatorações maiores; exigem a regressão da Fase 0).
- 4.3 (dividir o `jvcs.dpr` em units; depende das fases 0 e 1).

### Riscos já mapeados

- Muitos avisos W1057/W1058 (616 no build, 497 em arquivos do console): não fazer cast em massa;
  corrigir só onde um teste com acento falhar.
- `common\JVCSClientObj.pas` tem 24.701 linhas repetitivas: não limpar à mão sem antes dividir o
  `jvcs.dpr`.

## O que já foi feito

Plano 1 (`IMPROVEMENTS_PLAN.md`): Tasks 1 a 5 feitas; Task 6 pulada por decisão do usuário; Tasks 7 a
10 substituídas pelo plano 2.

Plano 2 (`IMPROVEMENTS_PLAN_2.md`, seção "Progresso"):

- Bugs: 1.1 a 1.5, 1.7 a 1.16 e 1.18 corrigidos (1.6 e 1.17 pendentes).
- Modernização: 3.4 (`TCommand` tipado), 3.9 (`FreeAndNil`), 3.10 (`NOFORMS`), 3.11 (parte) e
  3.7/3.8 (helpers nativos e CRC por `System.ZLib`) feitos.
- Release: configuração Release compila (2.5).
- Estrutura: units consolidadas em `common\` (4.1/4.2) e início da 4.3 (`ConsoleText.pas`).
- **Fase 0**: Projeto de teste descartável criado (ID 84: `teste_jvcs_regressao_20261222_012708`) com:
  - 3 módulos em família 3 (`.pas` + `.dfm`): normal, oculto, acentuado
  - 1 label: `LABEL_TESTE_REGRESSAO_20261222_012708`
  - Script de regressão `console/test_regression.sh` validando 25 comandos (15 PASS, 10 FAIL com baseline)

O detalhe de cada item e como foi verificado está no `IMPROVEMENTS_PLAN_2.md`.

## Histórico recente do console

- `7c9dc65` console: units compartilhadas em common e erro de CRC no checkin
- `f66c76a` console: remove arquivos sem uso
- `636ca91` console: revisao, correcao de bugs e modernizacao
- `6b4825a` Console compila no XE7
- `6fc617a` JEDI VCS para Delphi XE7

## Armadilhas

- O console lê um `.env` na pasta atual ou ao lado do executável. Há um em `console\bin\debug\.env`,
  fora do git. **Contém configuração local: não copiar o conteúdo para documentos, commits ou
  serviços externos.** Sem ele em `compilados`, o console para com
  `GET_SERVER_TIME failed: error 11001`.
- **Relógio do drive `T:` adiantado** (~2 min): com `.dcu` antigos o `dcc32 -B` não recompila e ainda
  dá "OK". O `compila.ps1` apaga os `.dcu`; na IDE usar *Build*, não *Compile*.
- Arquivos Delphi **não são UTF-8** (cp1252, finais de linha mistos). Editar preservando os bytes.
- As units compartilhadas ficam uma só vez em `common\`: corrigir ali vale para console, GUI, DLL e
  diff. As diretivas por projeto vêm do `COMPOPT.INC` de cada um.
- `components\ClientListView.pas` redeclara `TListView`; precisa vir depois de `Vcl.ComCtrls` no
  `uses`.

## Onde está cada coisa

| Caminho | Conteúdo |
|---|---|
| `console\jvcs.dpr` | programa do console |
| `console\COMPOPT.INC` | diretivas de compilação do console |
| `console\jvcs_params.txt` | uso da linha de comando (documento original, 2007) |
| `console\tests\` | `ConsoleTests.dpr` e `testa.ps1` |
| `console\IMPROVEMENTS_PLAN.md` | plano 1 (histórico) |
| `console\IMPROVEMENTS_PLAN_2.md` | plano 2 (revisão atual, detalhada) |
| `common\` | units compartilhadas do cliente |
| `..\HANDOFF.md` | handoff geral do port |
| `..\README.md` | visão do repositório |
