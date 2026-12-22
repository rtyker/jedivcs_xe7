# JVCS Console - Redistribuíveis

Esta pasta contém os binários necessários para executar o cliente de console JVCS.

## Arquivos

| Arquivo | Descrição |
|---------|-----------|
| `jvcs.exe` | Cliente de console (Win32, Delphi XE7) |
| `FVCSCrypt.dll` | DLL de criptografia (requerida em tempo de execução) |
| `.env.example` | Modelo de arquivo de configuração de ambiente |

## Requisitos

- **Windows** (x86 ou x64 com WoW64)
- **Oracle Client** (Instant Client 12.2+) no PATH para conectividade Oracle
- **Wine 6.0+** (se executando no Linux/macOS via Wine)

## Uso Rápido

```bash
# 1. Copie .env.example para .env e edite
cp .env.example .env
# edite .env com suas credenciais

# 2. Execute (Windows)
jvcs.exe -listprojects

# 3. Execute (Linux/macOS via Wine)
export WINEPREFIX=/caminho/para/wineprefix
export DISPLAY=:0
wine jvcs.exe -listprojects
```

## Comandos Principais

```bash
jvcs.exe -listprojects                    # Lista todos os projetos
jvcs.exe -listproject <nome_ou_id>        # Lista módulos de um projeto
jvcs.exe -openproject <nome_ou_id>        # Abre projeto para operações
jvcs.exe -checkin <modulo> ["comentario"] # Check-in de módulo
jvcs.exe -checkout <modulo>               # Checkout de módulo
jvcs.exe -getmodule <modulo> [rev=1.0]    # Baixa módulo
jvcs.exe -syncproject <projeto>           # Sincroniza projeto
jvcs.exe -help                            # Ajuda geral
jvcs.exe -help <comando>                  # Ajuda de comando específico
```

## Variáveis de Ambiente (.env)

| Variável | Descrição |
|----------|-----------|
| `JVCS_SERVER` | Servidor:porta (ex: `localhost:2106`) |
| `JVCS_USER` | Usuário de acesso |
| `JVCS_PASSWORD` | Senha |
| `JVCS_PROJECT` | Projeto padrão (nome ou ID) |
| `JVCS_BRANCH` | Branch (se BRANCHING habilitado) |

## Compilação

Compilado com **Delphi XE7 (v28.0)** - Build Debug (sem otimização, com logs).

```bash
# Para recompilar:
cd ..
./compilados/build_console.sh  # ou use o script de build apropriado
```

## Licença

Projeto JEDI VCS - GPL v2+
Original: http://jedivcs.sourceforge.net/
Port para Delphi XE7: mantido em https://github.com/rtyker/jedivcs_xe7