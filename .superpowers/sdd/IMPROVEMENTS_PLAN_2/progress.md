# SDD ledger — plan: T:\projetos\jvcs_from_source\jvcs_xe7_sourcecode\console\IMPROVEMENTS_PLAN_2.md

Setup: plano lido (2026-12-21). Não há spec separada: o próprio plano é a autoridade. Ledger iniciado no diretório do workspace deste plano.

Ruling: executar na árvore atual, branch main, sem worktree/commit — o repositório já trabalha em main, o usuário pediu execução imediata e o plano manda commitar só quando pedido — custo se errado: as mudanças dividem a árvore já suja com alterações não relacionadas.
Ruling: os scripts do executing-plans são bash e este ambiente é PowerShell-only — ledger mantido à mão no mesmo formato — custo: nenhum.
Ruling: conjunto desbloqueado = 3.7 e 3.8 — são os únicos itens com verificação local equivalente à que o plano exige (testes de equivalência das funções puras) — custo se errado: a regressão fim-a-fim continua pendente.

Deferred (blocked or needs decision): 3.12 (exige dados acentuados/regressão - Wine console encoding bug, requires Delphi source changes to use WriteConsoleW), 2.3/2.4 (servidor/medição), 3.11 BRANCHING (decisão), 4.3 (depende das fases 0 e 1).

Item 3.6: **COMPLETE** (22/12/2026). TTableWriter integrado nos comandos de lista:
- Criada classe `TTableWriter` em `ConsoleText.pas` com suporte a definição de colunas, cabeçalhos, separadores e paginação
- Integrada nos comandos `listprojects`, `listproject`, `listlocks` substituindo chamadas repetitivas de `StrAlign`/`Write`
- `listprojects`: 6 colunas (ID, Project Name, Created, Creator, Del, Description)
- `listproject`: 9 colunas (ID, File Path, File Name, Version, Out, Owner, Hid, Stamp, CRC)
- `listlocks`: 6 colunas (ID, Module Path, Module Name, Version, Owner, Locked)
- Paginação automática a cada `LinesPerPage` linhas
- Mantida compatibilidade exata de formato de saída (colunas, larguras, separadores)
- Restaurada implementação original de `GetParamStr` para corrigir parsing de linha de comando
- Build OK, regressão 15 PASS / 10 FAIL (baseline), testes unitários 10837 PASS

Item 3.8: complete (sem commit, não pedido; tests: console\tests\testa.ps1 → 10556 verificações, 0 falhas; CRC idêntico ao Abbrevia em arquivos de 0, 1, 2, 255, 65535, 65536 e 65537 bytes; velocidade 8 MB x 10: 62-93 ms contra 188-266 ms; builds console/GUI/servidor OK).
Item 3.7: complete (sem commit, não pedido; PathAddSeparator → IncludeTrailingPathDelimiter nos 23 usos, equivalência testada em 10 caminhos; StrTokenToStrings → SplitTokens em ConsoleText nos 2 usos, equivalência testada em 12 amostras; GetSizeOfFile e strAfter mantidos na JCL porque o XE7 não tem TFile.GetSize nem IndexOf case-insensitive; builds console/GUI/servidor OK).
Final review: subagente general → Ready to merge: Yes; sem Critical/Important.
Final: correction (3.7): TStringHelper.Split é equivalente a StrTokenToStrings no XE7 (não gera token após separador final); os 2 usos foram trocados e testados.
Final: minor (deferred): comparar também o CRC do arquivo de 8 MB no teste; hoje ele só mede tempo (ConsoleTests.dpr).
Final: minor (deferred): renomear TestNativeReplacements para TestPathAddSeparator.
Final: minor (deferred): comentar em Checksum.pas que LongInt(CRC) preserva os bits por compatibilidade com o CRC gravado no banco.
Final: minor (deferred): laço until BytesRead < BufSize para em leitura curta, não em EOF (comportamento pré-existente).
Final: nota (sem ação): IncludeTrailingPathDelimiter é DBCS-aware e PathAddSeparator não era; em pt-BR SBCS não muda nada.

Item 0.3: complete (sem commit; MatchWithFilter e TZHandling adicionados ao ConsoleTests.dpr; console\tests\testa.ps1 → 10837 verificações, 0 falhas).

Item 0.1 (Fase 0.1): **COMPLETE** (21/12/2026). Projeto de teste descartável criado no Oracle via SQL direto:
- Projeto ID 84: `teste_jvcs_regressao_20261222_012708` (descrição com acentuação)
- Módulos (família 3 = Delphi forms .pas+.dfm):
  - 20690: `modulo_teste.pas` + `.dfm` (normal)
  - 20691: `modulo_oculto.pas` + `.dfm` (hidden = true)
  - 20692: `modulo_accentuado.pas` + `.dfm` (nome acentuado)
- Label ID 5: `LABEL_TESTE_REGRESSAO_20261222_012708` (descrição com acentuação)
- Arquivos de teste criados em `c:\teste_jvcs\` (pas/dfm correspondentes)

Item 0.2 (Fase 0.2): **COMPLETE** (21/12/2026). Script de regressão `console/test_regression.sh` criado e executado:
- Testa 25 comandos do console contra o projeto de teste
- Captura saída e código de saída para cada comando
- Baseline salvo em `compilados/regression_<timestamp>/`
- Resultado: 15 PASS, 10 FAIL (falhas esperadas: getmodule/checkout/undocheckout precisam openproject prévio; syncproject falha pois blobs são dummy HEXTORAW('00') não ZIP válido)
- Problema de encoding observado: acentos em descrições aparecem como `????` no output do console (item 3.12)

Item 1.6 / 2.2: **COMPLETE** (21/12/2026). `CBroker.WaitForAnswer` agora respeita o timeout:
- Loop usa tempo restante dinâmico (não mais 10ms fixo) — resolve 2.2 (latência desnecessária)
- TimeOut > 0: espera até timeout, retorna FALSE, `FErrorMsg='Request timed out'`
- TimeOut <= 0: espera infinita (comportamento legado mantido)
- Testado: console tests 10837 PASS, server build OK, regressão 15 PASS / 10 FAIL
- Commit: b0bad95

Item 1.17: **COMPLETE** (21/12/2026). `SetVCSReadOnlyFile` unificada com `GetAlwaysWritableFileTypes`:
- Removeu acesso direto ao Registry (duas chaves diferentes: `Options\AddFilters` vs `Mask`)
- Usa `GetAlwaysWritableFileTypes` (cacheado) e `IsFileTypeAlwaysWritable` de `JVCSClientFunctions`
- Corrigiu lógica: arquivo/família -> readonly se NÃO estiver na lista always-writable; antes aplicava flag invertida
- Removeu unit `Registry` do `uses` do console
- Build console OK, testes 10837 PASS, regressão 15 PASS / 10 FAIL
- Commit: 9d0e4d8

Item 2.1: **COMPLETE** (21/12/2026). Busca por módulo otimizada em `internSyncOneProject`:
- Substituído busca linear O(N²) por lookup O(1) usando arrays simples (sem Generics.Collections)
- Duas estruturas: `VersionModuleToIndex` (ModuleID -> índice em VersionList) e `UniqueModuleIDs` + `ModuleIndexLists` (ModuleID -> lista de índices em GetLatestRevisions)
- Substitui 3 buscas lineares: módulo oculto, membros da família, e membros da família no checkout
- Usa arrays dinâmicos (`array of Integer`, `array of TList`) compatíveis com Delphi XE7
- Build OK, testes 10837 PASS, regressão 15 PASS / 10 FAIL
- Commit: 0c9df2d

Item 3.11 (parte): **COMPLETE** (21/12/2026). Remoção de código morto:
- `INTERNALOBJECTEXECUTION` removido: código morto removido de `JVCSConnect.pas` (paths `{$IFNDEF}`/`{$ELSE}` eliminados, `FInstance`, `FResponseBroker`, `InternalExecuteObject` condicional removidos)
- `WaitForAnswer` em `CBroker.pas`: corpo morto após `Exit` removido (item 3.11 menciona "corpo de WaitForAnswer após Exit")
- `PadR` já removido anteriormente
- `BRANCHING` mantido (depende de decisão do usuário)
- Build console/servidor OK, testes 10837 PASS, regressão 15 PASS / 10 FAIL
- Commit: c1c39fd

Item 3.1: **COMPLETE** (21/12/2026). Substituição de 42 blocos `with` por variáveis locais em `jvcs.dpr`:
- Todos os 42 blocos `with` substituídos por variáveis locais explícitas
- Adicionadas declarações de variáveis necessárias nas sections `var` das funções afetadas
- Correção de escopo de variáveis (ModulePath, RevisionExtension acessados via variáveis locais)
- Build OK, testes 10837 PASS, regressão 15 PASS / 10 FAIL
- Commit: 2f11f9f

Item 3.2: **COMPLETE** (22/12/2026). Modernização das funções de data/hora UTC:
- `FileGetUTCDateTime` → `TFile.GetLastWriteTimeUtc` (System.IOUtils)
- `FileSetUTCDateTime` → `TFile.SetLastWriteTimeUtc` (System.IOUtils)
- Removida lógica manual de conversão UTC (IsUTCVolume, GetVolumeInformation, FileTimeToSystemTime, etc.)
- Adicionado `System.IOUtils` ao uses
- `IsUTCVolume` mantido para compatibilidade (não mais usado internamente)
- Build console/servidor OK, testes 10837 PASS, regressão 15 PASS / 10 FAIL
- Commit: af7b5d1

Item 3.3: **COMPLETE** (22/12/2026). Introdução de generics (TList<T>, TDictionary<K,V>) em `jvcs.dpr`:
- Substituído `TList` (ponteiros) por `TList<Integer>` em `IdxList`, `ModuleIndexLists`, `Projects`
- `Projects` agora é `TList<Integer>` em vez de `TList` com ponteiros
- Adicionado `System.Generics.Collections` ao uses
- Casts perigosos removidos (Integer ↔ Pointer)
- Build OK, testes 10837 PASS, regressão 15 PASS / 10 FAIL
- Commit: cf92d80

Item 3.5: **COMPLETE** (22/12/2026). Análise de opções unificada para comandos de sync:
- Criado record `TSyncOptions` e função `ParseSyncOptions` para centralizar parsing
- `CmdProcSyncProject` e `CmdProcSyncProjectGroup` agora usam parser unificado
- Eliminada duplicação de código de parsing em `CmdProcSyncProject`, `CmdProcSyncProjectGroup`, `CmdProcLabelProject`
- Build OK, testes 10837 PASS, regressão 15 PASS / 10 FAIL
- Commit: 97c53d4

Preparado: tools\EncryptSrvPassword.exe (gera o valor de Oracle8 NativeDBPassword) e tools\JVCSSrv.ini.template.
