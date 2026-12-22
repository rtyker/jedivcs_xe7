# Handoff: JEDI VCS para Delphi XE7

Situação em 17/12/2026. Leia também `README.md` e `crypt/README.md`.

## Objetivo

Portar o JEDI VCS (cliente, console e servidor) do Delphi 7 para o XE7, **somente Windows**.

Decisões do usuário:

- **A GUI deve continuar parecida com a original.** Não mudar o visual sem pedido.
- Por dentro pode modernizar: trocar rotinas legadas por nativas e remover CLX, FPC, Linux e
  Delphi antigo.
- Correções de verdade, sem remendos.
- E-mail não é usado neste projeto.
- Senhas começando com `#` não são usadas; não reproduzir esse caso na DLL.

## Como trabalhar com este usuário

- Responder em **português**.
- **Testar antes de afirmar** que funciona, e dizer o que não foi testado.
- O build por script precisa mostrar **os mesmos erros que a IDE**. Não ajustar o projeto só para
  o script passar, e não usar a IDE para compilar.
- Fazer o que foi pedido. Quando o pedido for "verifique", não sair implementando.
- **Commit só quando pedido.**
- Ambiente Windows: usar PowerShell e caminhos absolutos.
- Em código Delphi: `try/finally` ao criar objetos e `FreeAndNil`.

## Estado

| Projeto | Arquivo | Situação |
|---|---|---|
| Cliente GUI | `client/gui/Jedivcs.dproj` | compila; funcionamento aprovado pelo usuário antes da reorganização |
| Cliente console | `console/jvcs.dproj` | compila e executa; **15/25 comandos validados** contra servidor real (21/12/2026) |
| DLL de cripto nova | `crypt/dll/FVCSCrypt.dproj` | compila e confere com a original (ver abaixo) |
| Servidor | `server/JVCSSrv.dproj` | compila e roda no Wine (Oracle via FireDAC); **validado contra Oracle Docker** `oracle_jedi_vcs` (21/12/2026) |
| Diff | `client/diff/JEDIVCSDiff.dpr` | não portado, não tentado |
| DLL da IDE | `client/dll/JediVCSDLL.dpr` | **não compila**; o `.dpr` commitado aponta para 30 arquivos que não existem |

Depois da limpeza de código (`600fa6a`) a GUI compila, abre e fecha normalmente. Em 18/12/2026, com as units compartilhadas movidas para `common\`, o usuário testou a GUI e confirmou que funciona.

Git: branch `main`, remoto `origin` em `rtyker/jedivcs_xe7` por SSH, com chave própria deste repositório
(configurada em `core.sshCommand`).

## Compilar

```powershell
.\compila.ps1                                  # GUI
.\compila.ps1 -Dproj console\jvcs.dproj        # console
.\crypt\testa.ps1                              # DLL de cripto e comparação
```

Saída em `compilados\` (ignorada pelo git). O log fica em `build.log` na pasta de saída.

Componentes em `C:\componentes\xe7\`: JVCL 3.49 e JCL, VirtualTreeView 7.6.6, SynEdit 2.1.0-beta.

## Armadilhas

- **Relógio do drive `T:` adiantado** (cerca de 2 minutos). Com `.dcu` antigos, o `dcc32 -B`
  não recompilava e ainda assim dava "OK". O `compila.ps1` apaga os `.dcu` antes. Na IDE, usar
  *Build*, não *Compile*.
- **PropertyGroup depois de `<ProjectExtensions>`** no `.dproj` é ignorado pela IDE (o msbuild lê).
- Os arquivos Delphi **não são UTF-8**. Editar preservando os bytes (por exemplo, com o encoding
  28591) para não estragar acentos. Há finais de linha mistos.
- O msbuild com o Library Path completo estoura o limite de linha de comando; por isso o script
  chama o `dcc32` direto.
- As units do cliente que o console e a GUI compartilham ficam **uma só vez em `common\`**: `JVCSClasses`, `JVCSClientConsts`, `JVCSClientDispatcher`, `JVCSClientFunctions`, `JVCSClientObj`, `JVCSClientObjBase`, `JVCSConnect`, `JVCSNewClientObj`, `JVCSTypes`, `TZHandling` e `JVCSFunctions` (esta também do servidor). Corrigir ali vale para todos. As diretivas por projeto (`JVCSCONSOLECLIENT`, `NOFORMS`) vêm do `compopt.inc` de cada projeto. Continuam duplicadas só as units de tela entre `client/gui` e `client/dll` (a DLL ainda não compila) e o `compopt.inc`.
- `components\ClientListView.pas` redeclara `TListView`; precisa vir depois de `Vcl.ComCtrls` no
  `uses`. Substitui o antigo componente de terceiros, sem pacote de design.

## Pendências

### Funcionais (código desativado durante o port)

- `client/gui/JVCSClientFunctions.pas`, `IsFileDirtyCRC`: a chamada do CRC está comentada e
  `LocalCRC` fica em 0, então devolve "modificado" sempre que o CRC de referência não é zero.
- `client/gui/VCSProcBase.pas`: trechos marcados `TODO -oFL` (ajuda, impressora, abas acopladas,
  mostrar no Explorer).
- `components/FavOpenDialog.pas`: `TaskModalDialog` está vazio e não define o retorno.

### Servidor

Compila e roda no Wine (XE7). Estado em 21/12/2026:

- `server/JVCSSrv.dproj` criado (o servidor não tinha projeto XE7). Define `ORACLESRV` e
  `SRVCRYPTINTERNAL`. Banco do usuário: Oracle.
- O DataModule original (`DMMain`, da NCOCI) não existe em lugar nenhum do histórico do
  repositório; `server/SrvDM.pas` foi criado com `SQLConn: TFDConnection`.
- A camada de banco (`SrvDBDef.pas`) foi portada da NCOCI/OCI para FireDAC
  (`TFDConnection`/`TFDQuery`), mantendo as propriedades que o resto do servidor usa.
- A `ServerCrypt.dll` não existe nesta máquina (o exe antigo a carrega em runtime);
  `crypt/ServerCryptInt.pas` tem agora a implementação interna (`SRVCRYPTINTERNAL`) usando
  a mesma cripto do cliente (`crypt/dll/FVCSCryptCore.pas`).
- **Runtime validado**: Wine prefix gravável `/tmp/opencode/wine_jvcsrv`, Oracle Instant Client
  12.2 via symlink, display `:0` ou Xvfb `:99`. Conecta ao Oracle Docker `oracle_jedi_vcs`
  (porta 1528 → 1521, serviço XE, user `jedi/jedi`).
- Fixes necessários para build/execução:
  - `SrvDBDef.pas`: `Params['Database']` (não `ParamByName`)
  - `JVCSSrv.dpr`: units `VclUI`, `StanIntf`, `StanOption` no `uses`
  - `RBroker.pas`: `CrackHeader` conversão AnsiString para function codes Unicode
- Script de startup: `start_docker_server.sh` (checks container, espera healthy, cria prefix,
  mata PID exato do servidor antigo, sobe JVCSSrv.exe, espera porta 2106).

### Console (regressão)

- Projeto de teste descartável criado no Oracle (ID 84: `teste_jvcs_regressao_20261222_012708`):
  - 3 módulos família 3 (`.pas` + `.dfm`): normal, oculto, acentuado
  - 1 label: `LABEL_TESTE_REGRESSAO_20261222_012708`
  - Arquivos em `c:\teste_jvcs\`
- Script de regressão: `console/test_regression.sh` (25 comandos, 15 PASS / 10 FAIL)
  - Falhas esperadas: `getmodule/checkout/undocheckout` precisam `openproject` prévio; `syncproject` falha pois blobs dummy não são ZIP válido
  - Baseline salvo em `compilados/regression_<timestamp>/summary.log`
- Encoding: acentos aparecem como `????` no output do console (item 3.12 do plano)

### Diff e DLL da IDE

Há uma tentativa de port da DLL da IDE **sem commit** em `client/dll` (apenas no disco local), com
`.bat` e arquivos `_minimal` de teste. Ela ainda não compila e apaga o `JediVCSDLL.cfg`, que
define a pasta de saída. Revisar antes de aproveitar.

`client/diff/TZHandling.pas` e `client/dll/TZHandling.pas` têm na linha 230 o mesmo defeito já
corrigido no console (`FormatSettings.FormatSettings`).

### Texto ANSI/Unicode

Há muitos avisos W1057/W1058, concentrados em `JVCSClientObj.pas` e no código de protocolo. Não
fazer *cast* em massa. Testar nomes e comentários acentuados contra o servidor e corrigir o que
aparecer errado.

### Criptografia

Ver `crypt/docs/pendencias.md`. Em resumo: sem senhas iniciadas por `#`, 6.000 casos sem
divergência; a faixa do preenchimento (55..125), o lote grande e o truncamento em 63/64 do
`Encrypt2` foram medidos e reproduzidos. O login (`Encrypt2`) foi aceito pelo servidor real com a DLL
nova (ver `pendencias.md`); falta validar o `Encrypt1` trocando uma senha de teste. Os
clientes continuam usando a DLL original, `crypt/FVCSCrypt.dll`; não sobrescrever.

## Configuração local

O console lê um arquivo `.env` na pasta atual ou ao lado do executável. Há um em
`console\bin\debug\.env`, fora do git. **Contém configuração local: não copiar o conteúdo para
documentos, commits ou serviços externos.** Sem ele em `compilados`, o console para com
`GET_SERVER_TIME failed: error 11001`.

## Material antigo

`T:\projetos\jvcs_from_source\jedivcs_source_antigo` (fora do repositório): projeto anterior,
notas da engenharia reversa (`reverse\`) e `historico.bundle` com o git antigo. Ver o
`LEIA-ME.md` de lá. É referência; não editar.
