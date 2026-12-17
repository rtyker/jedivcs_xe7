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
| Cliente console | `console/jvcs.dproj` | compila; só foi testado que abre |
| DLL de cripto nova | `crypt/dll/FVCSCrypt.dproj` | compila e confere com a original (ver abaixo) |
| Servidor | `server/JVCSSrv.dpr` | **não compila** |
| Diff | `client/diff/JEDIVCSDiff.dpr` | não portado, não tentado |
| DLL da IDE | `client/dll/JediVCSDLL.dpr` | **não compila**; o `.dpr` commitado aponta para 30 arquivos que não existem |

Depois da limpeza de código (`600fa6a`) a GUI compila, abre e fecha normalmente, mas o usuário
ainda não confirmou o uso (abrir projetos, histórico, ordenar colunas, acentuação).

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
- `client/gui`, `client/diff`, `client/dll` e `console` têm **cópias** de várias units, algumas
  diferentes entre si. Corrigir numa não corrige nas outras.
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

Primeiros erros na última tentativa (podem vir outros depois):

1. `server/COND_DEF.INC(55)`: expressão do Free Pascal que o XE7 não aceita.
2. `server/JVCSSrv.dpr`: `FastMM4` não encontrado. Ele, `FastMove` e `FastcodeCompareText`
   provavelmente podem sair.

**Perguntar antes qual banco de dados o usuário usa**; isso define o que precisa compilar.
O usuário disse que veria o servidor depois.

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
