# Plano 2: revisão, otimização e modernização do console (XE7)

> Estado atual e pendências centralizados em `HANDOFF.md` nesta pasta; este plano mantém o detalhe.

Escrito em 2026-12-18, após ler `jvcs.dpr` e as units de apoio. Substitui as Tasks 7 a 10 do
`IMPROVEMENTS_PLAN.md`. As linhas citadas são do código nessa data.

Origem de cada achado:

- **[testado]**: reproduzido num programa à parte.
- **[leitura]**: concluído pela leitura do código; reproduzir antes de corrigir.

## Regras

- Primeiro os bugs, depois desempenho, depois modernização. Não misturar os três na mesma mudança.
- Não alterar o protocolo com o servidor, a sintaxe dos comandos nem os códigos de saída sem decisão do usuário.
- Manter CRLF e os bytes originais. Build por `compila.ps1`. `try/finally` com `FreeAndNil`.
- Commit só quando pedido.

---

## Fase 0: rede de segurança

**0.1 Servidor e projeto de teste.** Um projeto descartável, com arquivos em família (`.pas` + `.dfm`),
um módulo oculto, um label e um arquivo com nome e comentário acentuados. Nunca usar projeto real: há
comandos que sobrescrevem e apagam arquivos. Todo comando exige login, inclusive `-help`.

**0.2 Script de regressão** (`console\testa.ps1`): roda cada comando, guarda saída e código de saída e
compara com a referência do executável atual.

**0.3 Testes sem servidor** para as funções puras: `StrAlign`, `TrimLines`, `LineParamStr`,
`MatchWithFilter`, `IsFileDirtyCRC` e `TZHandling`.

---

## Fase 1: bugs

### Risco de perder ou trocar arquivos

| # | Onde | Problema | Origem |
|---|---|---|---|
| 1.1 | `jvcs.dpr` 758, 1750, 2389, 2792 e 3803 | Com projeto no `.env` ou em `-project`, `ProjectName` já vem preenchido. Um comando com ID numérico (`syncproject 42`) só troca `ProjectID`, e `CheckOpenProject` resolve pelo nome antigo. **Opera no projeto errado**, inclusive com `deletehidden`. Afeta `syncproject`, `listproject` e `labelproject`. | [leitura] |
| 1.2 | `jvcs.dpr` 1104 e 1284 | `getmodule ... noprompt` liga `SyncNoPrompt` e não desliga. Na mesma sessão, o `checkout` seguinte sobrescreve sem perguntar. | [leitura] |
| 1.3 | `JVCSClientObjBase.pas` 459 | `ExtractBlobToFile` não faz nada, e não avisa, se o conteúdo não for zip; o sync lista o arquivo como atualizado. Além disso grava direto no destino: uma falha no meio deixa o arquivo truncado. Extrair para temporário e trocar no fim. | [leitura] |
| 1.4 | `jvcs.dpr` 982 e 1003 | No checkin, se a compressão de um arquivo da família falhar, os índices de `ZipFiles` deslocam e o conteúdo vai para a extensão errada. Deve abortar. | [leitura] |
| 1.5 | `Checksum.pas` 44; `JVCSClientFunctions.pas` 191 | `CRCInt` engole a exceção e devolve 0, com o erro só em `ErrorMsg`. **A Task 3 do plano 1 não funciona**: o `except` dela nunca dispara, e `sErr` não é lido. Arquivo ilegível com CRC de referência 0 passa por "igual"; no checkin (linha 1002) seria gravado CRC 0. | [testado] |

### Travamento e memória

| # | Onde | Problema | Origem |
|---|---|---|---|
| 1.6 | `components\CBroker.pas` 301 | `WaitForAnswer` ignora o timeout. Se o servidor parar de responder sem fechar a conexão, o console espera para sempre. Unit também usada pela GUI: testar as duas. | [leitura] |
| 1.7 | `jvcs.dpr` 2816 | `labelproject` repete sem limite se o servidor não criar o label e não der erro. | [leitura] |
| 1.8 | `jvcs.dpr` 3708 | `TrimLines` escreve no índice -1 quando a descrição começa com quebra de linha, e corrompe o cabeçalho da string. | [testado] o índice |
| 1.9 | `jvcs.dpr` 785 | `CheckOpenProject` lê `GetProjectId.ProjectDeleted` depois do `Free`. | [leitura] |
| 1.10 | `jvcs.dpr` 1880 | `listproject` acessa `OutputItems[-1]` se o módulo não estiver na lista de versões. | [leitura] |
| 1.11 | `JVCSClientFunctions.pas` 70 e 427 | `SizeOf` de buffer `Char` passado como número de caracteres: o dobro do real em Unicode. Usar `Length`. | [leitura] |

### Resultado errado

| # | Onde | Problema | Origem |
|---|---|---|---|
| 1.12 | `jvcs.dpr` 3690 | `StrAlign` deixa um `#0` em cada coluna preenchida. Quem redireciona a saída para arquivo recebe NULs. | [testado] |
| 1.13 | `jvcs.dpr` 697 | O comando é aceito sem diferenciar maiúsculas, mas depois localizado com `StrPos`, que diferencia. `-ListProjects` cai na sessão interativa, o que trava scripts. O `StrPos` também pode casar com outro trecho da linha, como a senha. | [leitura] |
| 1.14 | `jvcs.dpr` 2594 | `syncprojectgroup` aceita `readonly`, mas a ajuda diz `RO`, que é recusado. Aceitar os dois. | [leitura] |
| 1.15 | `jvcs.dpr` 1832 a 1842 | `diffonly`, `newonly` e `oldonly` param no primeiro arquivo sem diferença da família: `.pas` igual esconde `.dfm` alterado. | [leitura] |
| 1.16 | `jvcs.dpr` 2241 | A pergunta de sobrescrita no sync mostra o nome do arquivo principal, não o do membro que será gravado. | [leitura] |
| 1.17 | `jvcs.dpr` 527 | `SetVCSReadOnlyFile` recebe só `ModuleName`, sem o caminho. Também usa lista padrão e chave de registro diferentes de `GetAlwaysWritableFileTypes`, e aplica `bReadOnlyFlag` onde o comentário diz "RW". Unificar com `GetAlwaysWritableFileTypes`. | [leitura] |
| 1.18 | `jvcs.dpr` 3814 | Se o logout falhar, a exceção dele esconde o erro original e a conexão não é liberada. | [leitura] |

---

## Fase 2: desempenho

Medir antes e depois, com um projeto grande, uma medição por vez e sem outra carga na máquina.

**2.1 Busca por módulo.** Em `syncproject` e `listproject`, cada módulo percorre a lista inteira
(N x N), e `OutputItems[J]` devolve uma **cópia** do registro com strings a cada acesso. Montar uma vez
um `TDictionary<Integer, TList<Integer>>` de `ModuleID` para índices. Provável maior ganho de CPU.

**2.2 Espera da resposta.** O laço de `WaitForAnswer` acorda a cada 10 ms, o que pode somar até esse
tempo por requisição. O `labelproject` faz uma por módulo, e o sync uma por módulo alterado. Sinalizar
com `TEvent`, junto com 1.6.

**2.3 Tipo de volume.** `IsUTCVolume` chama `GetVolumeInformation` para cada arquivo. Guardar por drive,
ou eliminar via 3.2.

**2.4 Menos leitura de disco.** `FileExists` + data + CRC abrem o mesmo arquivo várias vezes.
Ler atributos uma vez e calcular o CRC só quando a data não decidir, sem mudar o resultado.

**2.5 Build Release.** O padrão é `Debug`, sem otimização, e nele o `ShowLog` monta o log de toda
resposta. Conferir a configuração `Release` com `compila.ps1 -Config Release` e usá-la para distribuir.

---

## Fase 3: modernização para o XE7

Disponibilidade conferida nos fontes do RTL do XE7. `System.Hash` não existe nessa versão.

| # | Hoje | Proposta | Risco |
|---|---|---|---|
| 3.1 | 44 blocos `with` no `jvcs.dpr` | Variáveis locais. Há nomes iguais entre globais e registros (`ModuleID`, `ProjectID`, `ModuleName`), causa fácil de erro. | médio |
| 3.2 | `FileGetUTCDateTime` e `FileSetUTCDateTime` com API direta | `TFile.GetLastWriteTimeUtc` e `SetLastWriteTimeUtc`. Comparar em NTFS, FAT e rede. | médio |
| 3.3 | `TList` com ponteiros e IDs convertidos em ponteiro | `TList<T>`, `TDictionary<K,V>` e `TObjectList<T>` no `jvcs.dpr` e no dispatcher | baixo |
| 3.4 | `Commands` com `PChar` e `Proc: Pointer` sem tipo | Registro com `string` e `TCommandProc`, verificado pelo compilador | baixo |
| 3.5 | Interpretação de opções repetida em cada comando | Uma rotina única que devolve um registro de opções; resolve a origem de 1.2 e 1.14 | médio |
| 3.6 | Cabeçalhos de tabela escritos coluna a coluna, repetidos | Um `TTableWriter` com a definição das colunas | baixo |
| 3.7 | `PathAddSeparator`, `StrTokenToStrings`, `strAfter`, `GetSizeOfFile` etc. (JCL) | `IncludeTrailingPathDelimiter`, `string.Split`, `TPath`, `TFile`. Manter a JCL onde não houver equivalente. Trocar `StrMatches` por `MatchesMask` só com testes: as regras podem diferir. | baixo |
| 3.8 | CRC por `AbUtils` | `crc32` de `System.ZLib`, só se for mais rápido **e** der valor idêntico: o CRC está gravado no banco | médio |
| 3.9 | `Free` solto; `except` que engole erro | `FreeAndNil` com `try/finally`; tratar ou registrar o erro | baixo |
| 3.10 | `Vcl.Forms` e `Vcl.Controls` num programa de console | Servem só a `ShowInputForm`, que ninguém usa no console. A Task 1 do plano 1 tirou a guarda `NOFORMS` do `uses`; restaurá-la e definir `NOFORMS` no console. | baixo |
| 3.11 | Código morto: `BRANCHING` (falta `JVCSBranchClientObj.pas`), `INTERNALOBJECTEXECUTION` desligado, corpo de `WaitForAnswer` após `Exit`, `PadR`, blocos comentados | Remover. `BRANCHING` depende de decisão. | baixo |
| 3.12 | Acentos na saída | Verificar console e saída redirecionada. Se houver erro, definir a página de código com `SetTextCodePage`. | baixo |

**Não propor agora**

- Trocar o ICS 5.28 pelo atual, ou o Abbrevia por `System.Zip`: afetam a rede e o formato gravado, e também a GUI.
- Limpar `JVCSClientObj.pas` à mão: são 24.701 linhas repetitivas, com cópias diferentes nos outros clientes. Só depois da Fase 4.
- *Cast* em massa para calar W1057/W1058. O build tem 616 desses avisos, 497 em arquivos do console. Corrigir só onde um teste com acento falhar.

---

## Fase 4: estrutura

**4.1 Units iguais para `common\`.** Idênticas entre console e os clientes que as têm:
`JVCSClasses`, `JVCSClientConsts`, `JVCSClientDispatcher`, `JVCSConnect`, `JVCSNewClientObj` e
`JVCSTypes`. Fazer antes de alterá-las nas fases 2 e 3, para não criar novas divergências.

**4.2 Units divergentes.** `JVCSClientFunctions`, `JVCSClientObj`, `JVCSClientObjBase` e `TZHandling`:
comparar, escolher a versão e só então mover. A GUI ganha junto o CRC, hoje desligado nela.

**4.3 Dividir o `jvcs.dpr`.** Em vez de uma unit por comando, cinco: opções e linha de comando, saída e
perguntas, consultas (`list*`), módulos (`checkin`, `checkout`, `undocheckout`, `getmodule`) e
sincronização e label. O estado global vira um `TConsoleContext`, com o projeto e as opções de cada
comando separados da sessão. Depende das fases 0 e 1.

---

## Ordem

1. **Fase 0**
2. **1.1 a 1.5**, depois o resto da Fase 1
3. **4.1**
4. **2.1 e 2.2**, medindo; depois o resto da Fase 2
5. **Fase 3**, itens de baixo risco primeiro
6. **4.2 e 4.3**

Sem servidor de teste já dá para fazer 1.5, 1.8, 1.9, 1.11, 1.12, 1.13, 3.4, 3.10 e 4.1.

## Decisões do usuário

1. Existe servidor e projeto descartável para testes?
2. Erro de sintaxe num comando e falhas dentro de `input` terminam hoje com código 0 (sucesso). Mudar para erro pode afetar scripts existentes. Muda?
3. `-help` deve funcionar sem servidor?
4. `BRANCHING` pode ser removido?
5. Após um `syncproject`, o projeto aberto na sessão é esquecido. Manter ou restaurar?

## Progresso (2026-12-18)

Executado sem servidor de teste. Build Debug e Release OK; `console\tests\testa.ps1` roda 10.498
verificações sem falha. O `jvcs.exe` foi executado só até a falha de conexão: **nenhum comando foi
testado contra um servidor**.

### Feito

| Item | O que foi feito | Verificação |
|---|---|---|
| 1.1 | Comando por ID limpa o nome do projeto herdado (`syncproject`, `listproject`, `labelproject`) | só leitura/build |
| 1.2 | `getmodule noprompt` não deixa mais o modo sem perguntas ligado | só leitura/build |
| 1.3 | `ExtractBlobToFile`: erro se o conteúdo não for zip; extrai para `.jvcstmp` e troca no fim | testado (`ConsoleTests`) |
| 1.4 | Checkin aborta se a compressão de um arquivo falhar | só leitura/build |
| 1.5 | `IsFileDirtyCRC` considera "modificado" arquivo ilegível; `CRCString` lança erro em vez de devolver CRC 0 | testado |
| 1.7 | `labelproject`: no máximo 3 tentativas | só leitura/build |
| 1.8 | `TrimLines` com texto iniciado por quebra de linha | testado |
| 1.9 | `ProjectDeleted` lido antes do `Free` | só leitura/build |
| 1.10 | `listproject`: módulo ausente da lista de versões | só leitura/build |
| 1.11 | `Length` em vez de `SizeOf` nos buffers `Char` | só leitura/build |
| 1.12 | `StrAlign` sem `#0` (o antigo escrevia `#0` depois do texto) | testado, igual ao antigo salvo o `#0` |
| 1.13 | Comando da linha de comando achado sem diferenciar maiúsculas e sem casar com senha | testado (`RawCommandLineFrom`) |
| 1.14 | `syncprojectgroup` aceita `RO` e `readonly` | só leitura/build |
| 1.15 | `diffonly/newonly/oldonly` pulam só o arquivo sem diferença | só leitura/build |
| 1.16 | Pergunta de sobrescrita do sync mostra o arquivo certo | só leitura/build |
| 1.18 | Logout que falha não esconde o erro original; conexão sempre liberada | só leitura/build |
| 3.4 | `TCommand` com `string` e `TCommandProc` | build |
| 3.9 | 234 `.Free` viraram `FreeAndNil` (units do console) | build |
| 3.10 | `NOFORMS` no console; `Vcl.Controls`/`Vcl.Forms` saíram do `uses` de `JVCSClientObjBase` | build |
| 3.11 | `PadR` e corpo morto de `WaitForAnswer` removidos | build |
| 2.5 | Configuração Release compila (exe 3.232.256 bytes contra 3.287.040 no Debug) | build |
| 4.1 e 4.2 | As 10 units do console que a GUI também tinha foram para `common\`, mais `JVCSFunctions` (que o servidor também tinha). Cópias da GUI, da DLL e do diff removidas; versão do console prevaleceu | build do console, da GUI e do servidor OK; testes do console OK; GUI abre. **Não testada em uso** |
| 4.3 (início) | `ConsoleText.pas` com `StrAlign`, `TrimLines`, `FmtStamp` e o parser de linha | testado |

### Não feito, e por quê

| Item | Motivo |
|---|---|
| Fase 0 (servidor e regressão por comando) | depende de servidor e projeto de teste (decisão 1) |
| 1.6 e 2.2 (tempo limite e espera da resposta) | o código antigo estava desligado por "testing"; um limite de 12 s pode cortar download grande. Precisa de servidor, e a unit `CBroker` também é da GUI |
| 1.17 (`SetVCSReadOnlyFile`) | mistura chaves de registro e listas diferentes; precisa decidir qual vale |
| 2.1, 2.3, 2.4 (desempenho do sync) | sem servidor não há como medir nem comparar saída antes e depois |
| 3.1, 3.2, 3.3, 3.5 a 3.8, 3.12 | refatorações maiores no `jvcs.dpr` e na data/CRC; só com a regressão da Fase 0 |
| 4.1 e 4.2 (units para `common\`) | altera os projetos da GUI, do diff e da DLL, e a DLL ainda não compila |
| Decisões 2, 3, 4 e 5 | mantido o comportamento atual (códigos de saída, `BRANCHING`, sessão) |
