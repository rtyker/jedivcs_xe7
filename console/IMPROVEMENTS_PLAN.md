# Plano de Melhorias: Console Client (JEDI VCS XE7)

> Estado atual e pendências: ver `HANDOFF.md` nesta pasta.
> As Tasks 7 a 10 foram substituídas pelo `IMPROVEMENTS_PLAN_2.md`.

## Contexto
- Projeto: `T:\projetos\jvcs_from_source\jvcs_xe7_sourcecode\console\`
- Target: Delphi XE7 (RAD Studio 15.0), Windows only
- Estado atual: Compila e funciona, mas tem debt técnico significativo

## Tasks

### Task 1: Remover conditionais legados (DELPHI6_UP, FPC, LINUX, CLX, KYLIX)
**Status: FEITA (2026-12-18).** Nenhuma ocorrência de `DELPHI6_UP`, `DELPHI5` ou `IFDEF FPC` resta nos `.pas`/`.dpr` do console. Build OK; `jvcs.exe` ainda não executado.

**Arquivos afetados:**
- `JVCSClientFunctions.pas` (linhas 46-70)
- `JVCSClientObjBase.pas` (linhas 6-8, 18-19)
- `TZHandling.pas` (linhas 31-51)

**Ação:** Remover todos `{$IFNDEF DELPHI6_UP}`, `{$IFDEF DELPHI6_UP}`, `{$IFDEF FPC}`, etc. Manter apenas o branch XE7+ (UNICODE, DELPHI6_UP sempre true).

**Verificação:** Compilar com `.\compila.ps1 -Dproj console\jvcs.dproj` — deve compilar sem warnings de diretivas desconhecidas.

---

### Task 2: Cache registry em GetAlwaysWritableFileTypes
**Status: FEITA (2026-12-18).** Cache em `FAlwaysWritableFileTypesCache`/`FCacheLoaded`, sem invalidação. Build OK; não testada em execução.

**Arquivo:** `JVCSClientFunctions.pas` (linhas 663-709)

**Problema:** Lê registry a cada chamada (chamado em loop de sync).

**Solução:**
- Adicionar variável global `FAlwaysWritableFileTypesCache: string` + `FCacheLoaded: Boolean`
- Ler registry apenas na primeira chamada
- Invalidar cache se necessário (opcional)

**Verificação:** Compilar + rodar `jvcs.exe -listprojects` — deve funcionar idêntico.

---

### Task 3: Fix IsFileDirtyCRC exception handling
**Status: INCOMPLETA.** O `except` acrescentado nunca dispara: `CRCInt` (`Checksum.pas`) engole a exceção e devolve 0 com o erro em `ErrorMsg`, que não é lido (confirmado em teste com arquivo inexistente). Ver item 1.5 do `IMPROVEMENTS_PLAN_2.md`.

**Arquivo:** `JVCSClientFunctions.pas` (linhas 210-222)

**Problema:** `try...except` vazio engole erros; retorna `LocalCRC := 0` → falso "igual".

**Solução:**
- Log do erro (OutputDebugString ou Exception log)
- Relançar ou retornar `True` (arquivo considerado "dirty" se não conseguiu ler CRC)
- Não retornar 0 silenciosamente

**Verificação:** Compilar + testar com arquivo inacessível — deve reportar "dirty" ou erro, não "igual".

---

### Task 4: Paths relativos no .dproj
**Status: FEITA.** Os `C:\componentes\...` saíram do `jvcs.dproj`; o build usa só o Library Path da IDE (`compila.ps1`).

**Arquivo:** `jvcs.dproj` (linhas 40-41)

**Problema:** `C:\componentes\xe7\JVCL349CompleteJCL27-Build5676\...` hardcoded.

**Solução:** Usar variável de ambiente `$(JVCS_COMPONENTS)` ou path relativo `..\..\..\componentes\xe7\...`

**Verificação:** Compilar com `.\compila.ps1 -Dproj console\jvcs.dproj` — deve achar units via Library Path da IDE.

---

### Task 5: Migrar TZHandling para System.TimeZone
**Status: FEITA (2026-12-18).** Reescrita com `TTimeZone.Local` (`System.DateUtils`); mesmas 5 funções públicas. Horário local na lacuna do horário de verão (que lança `ELocalTimeInvalid`) usa o offset de verão; horário ambíguo usa `ForceDaylight=True`, como a rotina antiga. Comparado com a rotina antiga: 0 diferenças em 2020-2030 (169.644 amostras); datas antigas mudam porque a antiga aplicava só as regras do ano corrente (ex.: jan/2000 no Brasil agora é GMT-2). Lacuna do horário de verão não exercitada (exigiria trocar o fuso do Windows). As cópias em `client\gui`, `client\diff` e `client\dll` seguem com o código antigo (Task 9).

**Arquivo:** `TZHandling.pas` (todo)

**Problema:** Código legacy `GetTimeZoneInformation` + DST manual; XE7+ tem `System.TimeZone.TTimeZone`.

**Solução:** Reimplementar `LocalDT2GMTDT`, `GMTDT2LocalDT`, `GetClientGMTDiff` usando `TTimeZone.Local.ToUniversalTime` / `ToLocalTime`.

**Verificação:** Compilar + testar timestamps em sync/checkin — devem bater com servidor.

---

### Task 6: Converter encoding para UTF-8 + line endings LF
**Status: PULADA (2026-12-18), por decisão do usuário.** A premissa não se confirmou: todos os `.pas` e o `jvcs.dpr` do console são ASCII puro (0 bytes acima de 127) e só têm CRLF (sem mistura), então não há ISO-8859-1 a converter. Os W1057/W1058 são conversões implícitas `AnsiString`<->`string` (616 no build, sendo 497 em arquivos do console, principalmente `JVCSClientObj.pas`), não encoding. Além disso o `.gitattributes` (`* -text`) mantém de propósito os bytes originais (cp1252, CRLF); converter para LF reescreveria todas as linhas. Os scripts `check_encoding.ps1` e `convert_encoding.ps1` não foram usados (o segundo faria essa conversão) e foram removidos da pasta. Se os warnings incomodarem, tratar como task nova de tipos, não de encoding.

*(Descrição original, mantida para referência)*
**Arquivos:** Todos `.pas` do console

**Problema:** Encoding 28591 (ISO-8859-1), CRLF/LF mistos, warnings W1057/W1058.

**Solução:** Salvar todos como UTF-8 com BOM, LF only. Usar ferramenta ou IDE.

**Verificação:** `git diff` mostra apenas mudanças de encoding/line-ending; compila sem W1057/W1058.

---

### Task 7: Extrair command handlers do jvcs.dpr
**Arquivo:** `jvcs.dpr` (3.842 linhas)

**Problema:** Monolito — 15 commands inline, variáveis globais, difícil testar.

**Solução:** Criar units separadas:
- `CmdOpenProject.pas`
- `CmdCheckinModule.pas`
- `CmdCheckoutModule.pas`
- `CmdListLocks.pas`
- `CmdListProject.pas`
- `CmdListProjects.pas`
- `CmdSyncProject.pas`
- `CmdSyncProjectGroup.pas`
- `CmdLabelProject.pas`
- `CmdUndoCheckout.pas`
- `CmdGetModule.pas`
- `CmdHelp.pas`
- `CmdInput.pas`
- `CmdExit.pas`
- `CmdProcTypes.pas` (types shared: `TCommandProc`, `TCommand`, etc.)

**Verificação:** Compilar + todos comandos funcionam (`-help`, `-listprojects`, `-openproject`, `-listlocks`, etc.)

---

### Task 8: Introduzir TConsoleContext (DI para estado global)
**Arquivos:** `jvcs.dpr` + novas units

**Problema:** Variáveis globais: `Server`, `Port`, `UserName`, `Password`, `Connection`, `ProjectName`, `ProjectID`, `ModuleName`, `ModuleID`, `SyncNoPrompt`, `CommandLine`, `InputFileName`, `EnvProject`, `EnvFileName`, `ExitSession`, `ExCode`, `StdInRedirected`, `ConsoleMode`.

**Solução:** Classe `TConsoleContext` com propriedades + métodos; instância única passada para command handlers.

**Verificação:** Compilar + rodar comandos — estado isolado, sem vazamento entre comandos.

---

### Task 9: Unificar units duplicadas em common/
**Análise:** Comparar `console\*.pas` com `client\gui\*.pas`, `client\dll\*.pas`, `client\diff\*.pas`

**Ação:** Mover units idênticas para `common\`; ajustar `uses` e search paths.

**Verificação:** Compilar console, gui, dll, diff — todos usam mesma unit.

---

### Task 10: Testes unitários para JVCSClientFunctions
**Arquivo:** Novo `TestJVCSClientFunctions.dpr` (DUnitX ou DUnit)

**Testes mínimos:**
- `IsFileDirty` (timestamp equal/newer/older)
- `IsFileDirtyCRC` (match/mismatch/error)
- `CompareFileTimeStamp`
- `MatchWithFilter` (wildcards, case-insensitive)
- `GetAlwaysWritableFileTypes` (cache hit/miss)
- `FileSetUTCDateTime` / `FileGetUTCDateTime` (roundtrip)

**Verificação:** `dcc32 TestJVCSClientFunctions.dpr` + rodar testes — todos passam.

---

## Ordem de Execução Recomendada
1. Tasks 1, 2, 3, 4 — Quick wins, independentes, baixo risco
2. Task 5 — Isolado, pode quebrar timezone se mal feito
3. ~~Task 6~~ — pulada (ver acima)
4. Tasks 7, 8 — Refatoração maior, dependem uma da outra
5. Task 9 — Cross-project, coordenação necessária
6. Task 10 — Por último, valida tudo

## Global Constraints
- **Não quebrar funcionalidade existente** — todos comandos testados devem continuar funcionando
- **Delphi XE7 only** — remover código para D7, FPC, Linux, CLX
- **Windows only** — assumir NTFS, APIs Win32
- **Try/finally + FreeAndNil** — estilo do projeto
- **Commit apenas quando pedido** — agrupar por task