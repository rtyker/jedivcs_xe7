# JVCS Console - Backlog de Melhorias e Otimizações

> **Status**: Análise pós-Fase 3 (Modernização XE7 completa)  
> **Data**: 2026-12-22  
> **Base**: `jvcs.dpr` (3.790 linhas) + `ConsoleText.pas` (324 linhas) + `ConsoleTests.dpr` (430 linhas)

---

## 📊 Resumo Executivo

| Categoria | Itens | Crítico | Alto | Médio | Baixo |
|-----------|-------|---------|------|-------|-------|
| **Arquitetura/Refatoração** | 6 | 0 | 2 | 3 | 1 |
| **Qualidade de Código** | 8 | 1 | 2 | 3 | 2 |
| **Performance** | 4 | 0 | 1 | 2 | 1 |
| **Testes/Cobertura** | 5 | 0 | 2 | 2 | 1 |
| **Funcionalidades/UX** | 4 | 0 | 1 | 2 | 1 |
| **Técnico/Infra** | 3 | 1 | 1 | 1 | 0 |
| **TOTAL** | **30** | **2** | **9** | **13** | **6** |

---

## 🔴 CRÍTICO (2 itens)

### BACKLOG-001: Encoding de Acentos no Console Wine (Item 3.12 pendente) - PARCIALMENTE ENDEREÇADO
- **Problema**: Caracteres acentuados exibem como `????` (ex: `Criação` → `Cria???o`)
- **Causa Raiz**: Oracle client (OCI) → Delphi string conversion perde acentos **antes** da saída no console
  - Database armazena CP1252 correto: `Criação` = `43726961E7E36F` (E7=ç, E3=ã)
  - OCI retorna dados mas conversão para UnicodeString Delphi falha para chars > 0x7F
  - Console output layer recebe strings já corrompidas (`?` em vez de acentos)
- **Infraestrutura Implementada** (commit 57a2e97):
  - Nova unit `ConsoleOutput.pas` com detecção de Wine via `WINEPREFIX`
  - Cria arquivo temporário UTF-8 com BOM para wrapper script
  - `TTableWriter` usa `ConsoleWriteLine` (pronto para Unicode)
  - Arquivo temp em `C:\users\<user>\AppData\Local\Temp\jvcs_wine_output_<PID>.tmp`
- **Próximos Passos** (root cause fix):
  - Fix em `JVCSConnect.pas` / `JVCSClasses.pas` / OCI layer para conversão correta CP1252→UTF-16
  - Ou usar `OCI_CHARSET_ID` / `NLS_LANG` correto na conexão Oracle
  - Wrapper script ler arquivo temp e exibir com `cat`/`iconv`
- **Impacto**: UX quebrada para usuários PT-BR; descrições de projetos/módulos ilegíveis
- **Esforço**: Alto (requer mudança na camada OCI/connectivity)

### BACKLOG-002: Ausência de Tratamento de Exceção em `CheckinModule` - **COMPLETO** (commit 7fe3951)
```pascal
// no exception handling!
```
- **Local**: `CmdProcCheckinModule`, após `ZipFiles.AddFile(ModuleFileName, ExtractFileName(ModuleFileName))`
- **Risco**: Se compressão falhar, exception não tratada vaza para usuário
- **Correção Aplicada**: `try/except` envolvendo `CRCInt`, `GetSizeOfFile`, `TFileStream.Create`, `AddInputItem` com mensagem contextual `'Checkin failed for file "%s": %s'`
- **Verificação**: Build OK, 10837 testes PASS, regressão 15/10 baseline

---

## 🟠 ALTO (9 itens)

### BACKLOG-003: Migração Completa para `TTableWriter` (CmdProcListBranches, LabelProject output)
- **Status**: 3/6 comandos migrados (`listprojects`, `listproject`, `listlocks`)
- **Pendentes**: 
  - `CmdProcListBranches` (linha 1617) - ainda usa `StrAlign` + `StringOfChar('=')` manual
  - Saída de label em `CmdProcLabelProject` (linha 2790, 2820-2839)
  - Saída de sync em `internSyncOneProject` (linha 2121, 2276, 2441, 2444-2445, 3275-3288)
- **Benefício**: Consistência, paginação automática, manutenibilidade

### BACKLOG-004: Estado Global Excessivo (22 variáveis globais)
```pascal
// Variáveis globais (linha 221-242):
StdInRedirected, ExitSession, ConsoleMode, ExCode,
Server, Port, UserName, Password, CommandLine, InputFileName,
ProjectName, ProjectID, EnvProject, EnvFileName, SyncNoPrompt,
ModuleName, ModuleID, LabelParamName, Connection, BranchName
```
- **Problema**: Acoplamento forte, difícil testar, race conditions em sessão interativa
- **Solução**: Introduzir `TConsoleContext` (record/class) encapsulando estado da sessão
- **Pré-requisito**: Fase 4 (divisão do `jvcs.dpr`)

### BACKLOG-005: `internSyncOneProject` - Função Monolítica (400+ linhas)
- **Métricas**: ~400 linhas, 25+ variáveis locais, 5 níveis de nesting
- **Responsabilidades**: 
  1. Build lookup structures (O(1) module access)
  2. Iteração de revisões
  3. Verificação de arquivos sujos/CRC
  4. Download/extração de blobs
  5. Criação de diretórios
  6. Prompts de usuário
  7. Atributos RO/RW
- **Solução**: Extrair `TSyncEngine` class com métodos `PrepareLookup`, `ProcessModule`, `DownloadRevision`, `HandlePrompts`

### BACKLOG-006: Duplicação de Lógica de Prompt (Yes/No/All/Break)
- **Ocorrências**: `internSyncOneProject` (linhas 2259, 2424), `CmdProcCheckinModule`, `CmdProcUndoCheckout`
- **Padrão**: `Prompt('Overwrite?', OptionsYesNoAllBreak)` repetido
- **Solução**: `TPromptHelper` com `ConfirmOverwrite`, `ConfirmCreateDir`, `ConfirmCheckout`

### BACKLOG-007: Magic Numbers/Strings em Colunas de Tabela
```pascal
// Exemplos:
Write(StrAlign('ID', 8), ' ');           // 8, 30, 25, 20, 50, 7, 3, 5, 9...
Write(StrAlign('Module Name', 30), ' ');
LinesPerPage = 20;
```
- **Problema**: Larguras hardcoded espalhadas; mudança requer edição em múltiplos locais
- **Solução**: `TColumnDef` constants ou configuração externa (JSON/INI)

### BACKLOG-008: `TTableWriter.WriteRow` - Array Open com Mismatch de Colunas
```pascal
// Problema: WriteRow aceita array open, mas não valida contagem vs colunas definidas
TableWriter.WriteRow([IntToStr(ModuleID), ModulePath, ...]); // 9 valores para 9 cols OK
TableWriter.WriteRow(['', '', '']); // 3 valores para 9 cols - preenche com '' silenciosamente
```
- **Risco**: Bugs silenciosos se ordem/quantidade de colunas mudar
- **Solução**: 
  - Overload `WriteRow(const AValues: TArray<string>)` com `Assert(Length(AValues) = Length(FColumns))`
  - Ou builder pattern: `TableWriter.Row.Add(ModuleID).Add(ModulePath)... .Commit()`

### BACKLOG-009: Ausência de Validação de Entrada em `LineParamStr`/`GetParamStr`
- **Problema**: Não trata aspas aninhadas, escapes, strings vazias entre aspas
- **Exemplo falho**: `command "arg with ""quotes"" inside"`
- **Solução**: Usar `TCommandLineParser` robusto ou validar casos edge

### BACKLOG-010: `ShowLog` só em `{$IFDEF DEBUG}` - Sem Log em Produção
- **Problema**: Em Release, falhas de comunicação com servidor são silenciosas
- **Solução**: `TLogger` com níveis (Debug/Info/Warn/Error) + output para arquivo/EventLog/syslog

### BACKLOG-011: `TTableWriter` - `AlignLeft` Não Implementado
```pascal
// Interface declara AlignLeft mas implementação ignora:
FColumns[idx].AlignLeft := AAlignLeft; // armazenado
// WriteRow sempre alinha à esquerda (StrAlign default)
```
- **Correção**: Implementar `StrAlign` com parâmetro `AlignLeft` ou `TAlignment`

---

## 🟡 MÉDIO (13 itens)

### BACKLOG-012: `internGetProjectCrossRef` - Recursão sem Limite de Profundidade
```pascal
function internGetProjectCrossRef(const nProjectId: Integer; var slProjectId: TStringList): Boolean;
// Chama a si mesma para cross-refs aninhados
```
- **Risco**: Stack overflow em grafos cíclicos ou profundos
- **Solução**: `TProjectGraph` com detecção de ciclos (visited set) + max depth

### BACKLOG-013: `CheckedOutByMeModuleList` - `TSortedIntegerList` Customizado
```pascal
CheckedOutByMeModuleList := TSortedIntegerList.Create;
// Uso: .Add, .IndexOf
```
- **Modernização**: Substituir por `TList<Integer>` + `Sort` + `BinarySearch` (Generics.Collections)
- **Benefício**: Menos código customizado, melhor performance

### BACKLOG-014: `FillChar` em Records (Linhas 919, 1168)
```pascal
FillChar(LatestRevision, SizeOf(TGetRevisionListByIdOutputItem), 0);
FillChar(WantedRevision, SizeOf(TGetRevisionListByIdOutputItem), 0);
```
- **Risco**: Se record contiver `string`/`interface`/dynamic array → memory leak/corruption
- **Verificação**: Confirmar se `TGetRevisionListByIdOutputItem` é POD (Plain Old Data)
- **Solução**: `Default(TGetRevisionListByIdOutputItem)` ou `ZeroMemory` só se POD

### BACKLOG-015: `TSyncOptions` - Record com 8 Campos Boolean/String
```pascal
TSyncOptions = record
  UseCRC, ChangeROAttrib, WithCross, ByLabel, ExtExitCode, NoPrompt: Boolean;
  LabelName: string;
  HandleHiddenModules: THandleHiddenModules;
end;
```
- **Melhoria**: Builder pattern `TSyncOptionsBuilder` para fluency:
  ```pascal
  Options := TSyncOptionsBuilder.Create
    .UseCRC
    .NoPrompt
    .WithLabel('v1.0')
    .Build;
  ```

### BACKLOG-016: Comando `input` - Sem Validação de Arquivo/Encoding
```pascal
function CmdProcInput(const Line: string; var ExtExitCode: Integer): Boolean;
// Abre arquivo, lê linhas, chama ProcessLine
```
- **Gaps**: 
  - Não valida encoding (assume ANSI/CP1252)
  - Não trata BOM UTF-8
  - Linhas muito longas truncadas silenciosamente
  - Sem proteção contra loop infinito (arquivo que se chama recursivamente)

### BACKLOG-017: `ReadPassword` - Windows-only, Sem Fallback
```pascal
function ReadPassword: string;
var StdIn, StdOut: THandle; ConsoleMode: Cardinal;
```
- **Problema**: Falha em Wine/redirected stdin; não há fallback para `Readln` mascarado
- **Solução**: Detectar `StdInRedirected` → usar `Readln` com aviso

### BACKLOG-018: `StrAlign` - Truncamento com `...` Perde Informação Crítica
```pascal
// Caminhos longos: "c:\muito\longo\caminho\arquivo.pas" → "c:\muito\lon..."
```
- **Melhoria**: `StrAlignSmart` que preserva início+fim do caminho (`c:\muito\...\arquivo.pas`)

### BACKLOG-019: `TrimLines` - Só Primeira Linha, Ignora Restante
```pascal
// Descrições multi-linha perdem contexto
```
- **Solução**: `TrimLinesMulti` com indicador de linhas ocultas (`... +3 more lines`)

### BACKLOG-020: `indicatorStrings` Arrays Globais - Magic Index
```pascal
IndicatorStrings: array [Boolean] of string = ('', '*'); // CheckedOut
DeletedStrings: array [Boolean] of string = ('', 'Deleted');
HiddenStrings: array [Boolean] of string = ('', 'Hidden');
IndicatorFileStrings: array [1..3] of string = ('', 'N', 'O'); // '', New, Old
```
- **Problema**: Índices mágicos (1,2,3) não tipados
- **Solução**: `TFileStatus = (fsClean, fsNew, fsOld)` + `TProjectStatus = (psActive, psDeleted)`

### BACKLOG-021: `SetConsoleOutputCP(1252)` + `SetConsoleCP(1252)` - Sem Verificação de Sucesso
```pascal
SetConsoleOutputCP(1252);
SetConsoleCP(1252);
// Não verifica GetLastError; falha silenciosa no Wine
```
- **Solução**: Verificar retorno; logar warning se falhar

### BACKLOG-022: `TSortedIntegerList` e `TList` Customizados - Substituir por Generics
- **Ocorrências**: `TSortedIntegerList` (CheckedOutByMeModuleList), arrays de `TList<Integer>` (ModuleIndexLists)
- **Modernização**: `TList<Integer>` + `TComparer<Integer>.Default` para sorted

### BACKLOG-023: `ProcessLine` - Switch Case Implícito via Loop Linear
```pascal
for I := Low(Commands) to High(Commands) do
  if AnsiCompareText(S, Commands[I].Name) = 0 then
```
- **Otimização**: `TDictionary<string, Integer>` (CommandName → Index) para O(1) lookup
- **Gain**: 16 comandos → irrelevante agora, mas boa prática

### BACKLOG-024: Comentários em Português/Inglês Misturados + Datas Antigas
```pascal
//thu 30.10.2003   S, T: string;
//thu 30.10.2003         GetVersionList.ExcludeHiddenModules := False;
// ESasse 29.02.2004
```
- **Padronização**: Inglês para comentários técnicos; remover datas/histórico (git tem)

---

## 🟢 BAIXO (6 itens)

### BACKLOG-025: `TTableWriter` - Suporte a Alinhamento Numérico (Right-align)
- **Necessidade**: Colunas ID, Version, CRC alinhadas à direita ficam melhor
- **Implementação**: `TAlignment = (taLeft, taRight, taCenter)` na coluna

### BACKLOG-026: `TTableWriter` - Suporte a Colunas Ocultas (Conditional Display)
- **Caso de uso**: `listproject` com `diffonly` esconde colunas Stamp/CRC se não aplicável
- **Implementação**: `Visible: Boolean` ou `VisibleWhen: TFunc<Boolean>` na coluna

### BACKLOG-027: `TTableWriter` - Exportação CSV/JSON/Markdown
- **Valor**: Integração com scripts, relatórios, CI/CD
- **API**: `WriteCSV(Stream)`, `WriteJSON(Stream)`, `WriteMarkdown(Stream)`

### BACKLOG-028: Help Contextual Melhorado (`-help <command>`)
- **Atual**: Mostra sintaxe + help text básicos
- **Melhoria**: Exemplos, parâmetros opcionais com defaults, see also

### BACKLOG-029: Completion/Autocomplete em Sessão Interativa
- **Feature**: Tab completion para comandos, project names, module names
- **Implementação**: `ReadLine` com history + completion callback

### BACKLOG-030: Configuração Externa (INI/JSON) para Colunas/Página/Cores
- **Exemplo**: `jvcs.ini`
  ```ini
  [Table]
  LinesPerPage=25
  ShowGridLines=True
  ID.Width=10
  ```

---

## 📈 Métricas de Código (Baseline)

| Métrica | Valor Atual | Target |
|---------|-------------|--------|
| Linhas `jvcs.dpr` | 3.790 | < 2.000 (após Fase 4 split) |
| Funções/Procedures | 35 | - |
| Variáveis globais | 22 | 0 (encapsular em Context) |
| `TTableWriter` cobertura | 3/6 comandos | 6/6 |
| Testes unitários | 10 (pure functions) | + integration tests |
| Cobertura comandos testados | ~40% | 100% |
| Warnings build (W1057/W1058) | ~600 | 0 (em código novo) |
| Complexidade ciclomática média | ~15 (internSyncOneProject: 35+) | < 10 |

---

## 🗓️ Roadmap Sugerido

### Sprint 1 (Imediato - Pós-Fase 3)
1. **BACKLOG-001** - Encoding acentos (crítico para PT-BR)
2. **BACKLOG-002** - Exception handling checkin
3. **BACKLOG-003** - Completar migração TTableWriter (listbranches, label output, sync output)

### Sprint 2 (Curto Prazo)
4. **BACKLOG-004** - `TConsoleContext` (prepara Fase 4)
5. **BACKLOG-005** - Extrair `TSyncEngine` de `internSyncOneProject`
6. **BACKLOG-006** - `TPromptHelper` centralizado
7. **BACKLOG-007** - Column definitions centralizadas

### Sprint 3 (Médio Prazo)
8. **BACKLOG-008** - `WriteRow` type-safe
9. **BACKLOG-009** - Command line parser robusto
10. **BACKLOG-010** - Logger production-ready
11. **BACKLOG-011** - `AlignLeft` implementado
12. **BACKLOG-013/022** - Substituir listas customizadas por Generics

### Sprint 4 (Fase 4 - Estrutura)
13. **BACKLOG-004** completo - Divisão do `jvcs.dpr` em 5 units
14. **BACKLOG-012** - `internGetProjectCrossRef` seguro
15. **BACKLOG-016** - `input` command robusto

### Backlog Contínuo
- **BACKLOG-025 a 030** - Nice-to-have UX features

---

## 🔗 Dependências

```mermaid
graph TD
    B001[BACKLOG-001: Encoding] --> B003[TTableWriter completo]
    B004[ConsoleContext] --> B005[TSyncEngine]
    B004 --> B006[TPromptHelper]
    B004 --> FASE4[Fase 4: Split jvcs.dpr]
    B003 --> FASE4
    B005 --> FASE4
    B007[ColumnDefs] --> B003
    B008[WriteRow Safe] --> B003
    B013[Generics Lists] --> B005
    B022[Generics Lists] --> B005
```

---

## ✅ Critérios de Pronto (Definition of Done)

Para cada item do backlog:
- [ ] Código compila sem warnings novos (W1057/W1058/W1050)
- [ ] Testes unitários passam (10.837+ verificações)
- [ ] Regressão 25 comandos: 15 PASS / 10 FAIL (baseline mantido)
- [ ] Build Server OK
- [ ] Documentação inline atualizada
- [ ] Commit atômico com mensagem convencional

---

## 📝 Notas de Implementação

### Padrão de Commit
```
tipo(escopo): descrição curta

- Detalhe 1
- Detalhe 2

Verificação: testes X, build Y, regressão Z
Refs: BACKLOG-XXX
```

### Exemplo
```
refactor(console): extract TSyncEngine from internSyncOneProject

- New class TSyncEngine with PrepareLookup, ProcessModule, DownloadRevision
- Reduced internSyncOneProject from 400 to 80 lines
- Added unit tests for lookup structures

Verificação: 10837 PASS, regression 15/10, server build OK
Refs: BACKLOG-005
```

---

*Documento gerado automaticamente via análise de código. Atualizar conforme itens forem endereçados.*