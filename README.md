# JEDI VCS para Delphi XE7

Port do JEDI VCS para Delphi XE7 (RAD Studio 15.0), somente Windows.
Origem do código: https://github.com/Libaud/JediVCS

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `client/gui` | Cliente GUI (`Jedivcs.dproj`) |
| `client/diff` | Ferramenta de diff |
| `client/dll` | DLL de integração com a IDE |
| `console` | Cliente de console (`jvcs.dpr`) |
| `server` | Servidor |
| `db` | Scripts de banco de dados |
| `common` | Units compartilhadas |
| `components` | Componentes incluídos no projeto |
| `crypt` | Units de criptografia, `FVCSCrypt.dll` original e o projeto para reproduzi-la (ver `crypt/README.md`) |

A `FVCSCrypt.dll` precisa estar na mesma pasta do executável do cliente.

## Compilação

```powershell
.\compila.ps1                              # cliente GUI
.\compila.ps1 -Dproj console\jvcs.dproj    # cliente de console
```

Compila com o Library Path da IDE e grava em `compilados`.

## Situação

- Cliente GUI: compila.
- Cliente de console: compila.
- Diff, DLL da IDE e servidor: ainda não portados.

## Licença

Ver `LICENSE`.
