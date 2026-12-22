#!/usr/bin/env python3
"""
JVCS Console - Windows Wrapper para agentes de IA

Objetivo: permitir que agentes executem operacoes do cliente JVCS (checkin,
checkout, listagem de modulos/projetos, diff, etc.) de forma estruturada,
sem precisar montar comandos brutos na mao.

Requisitos:
- Windows (nativo) - usa jvcs.exe diretamente
- Python 3.6+
- .env opcional ao lado do .exe para credenciais padrao

Uso:
    python jvcs.py -listprojects
    python jvcs.py -listproject 84
    python jvcs.py -openproject 84
    python jvcs.py -checkout "caminho\\modulo.pas"
    python jvcs.py -checkin "caminho\\modulo.pas" "comentario"
    python jvcs.py -undoCheckout "caminho\\modulo.pas"
    python jvcs.py -getmodule "caminho\\modulo.pas"
    python jvcs.py -syncproject 84
    python jvcs.py -help

Exemplo via API:
    from jvcs import JVCSWrapper
    jvcs = JVCSWrapper(r"C:\\caminho\\para\\jvcs.exe")
    resultado = jvcs.list_projects()
    if resultado['sucesso']:
        print(resultado['saida'])
"""

import os
import sys
import subprocess
import re
from dataclasses import dataclass
from typing import Optional, List, Dict


@dataclass
class JVCSResult:
    """Resultado padronizado de uma execucao do jvcs.exe"""
    sucesso: bool
    codigo_saida: int
    comando: str
    saida: str
    erro: str = ""

    @property
    def linhas(self) -> List[str]:
        return [l for l in self.saida.splitlines() if l.strip()]


class JVCSWrapper:
    """
    Wrapper para o cliente de console JVCS (jvcs.exe).

    Parameters
    ----------
    exe_path : str
        Caminho para o jvcs.exe. Se nao informado, procura no mesmo diretorio
        deste arquivo.
    server : str, opcional
        Servidor JVCS (ex: 'localhost:2106'). Usado se nao houver .env.
    user : str, opcional
        Usuario de acesso.
    password : str, opcional
        Senha de acesso.
    project : str, opcional
        Projeto padrao (nome ou ID).
    env_file : str, opcional
        Caminho para arquivo .env. Padrao: '.env' no diretorio do exe.
    """

    def __init__(
        self,
        exe_path: Optional[str] = None,
        server: Optional[str] = None,
        user: Optional[str] = None,
        password: Optional[str] = None,
        project: Optional[str] = None,
        env_file: Optional[str] = None,
    ):
        if exe_path is None:
            exe_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "jvcs.exe")

        self.exe_path = os.path.abspath(exe_path)
        if not os.path.isfile(self.exe_path):
            raise FileNotFoundError(f"jvcs.exe nao encontrado: {self.exe_path}")

        self.server = server
        self.user = user
        self.password = password
        self.project = project
        self.env_file = env_file or os.path.join(
            os.path.dirname(self.exe_path), ".env"
        )

        self._base_args: List[str] = []
        self._carregar_env()
        self._montar_args_base()

    # ------------------------------------------------------------------ #
    # Carregamento de configuracao
    # ------------------------------------------------------------------ #
    def _carregar_env(self) -> None:
        """Carrega variaveis de .env se existirem (nao sobrescreve env do SO)."""
        if not os.path.isfile(self.env_file):
            return

        try:
            with open(self.env_file, "r", encoding="utf-8") as f:
                for linha in f:
                    linha = linha.strip()
                    if not linha or linha.startswith("#"):
                        continue
                    if "=" not in linha:
                        continue
                    chave, valor = linha.split("=", 1)
                    chave = chave.strip()
                    valor = valor.strip().strip('"').strip("'")
                    if chave and valor:
                        os.environ.setdefault(chave, valor)
        except Exception:
            # .env opcional - falha silenciosa
            pass

        if not self.server:
            self.server = os.environ.get("JVCS_SERVER")
        if not self.user:
            self.user = os.environ.get("JVCS_USER")
        if not self.password:
            self.password = os.environ.get("JVCS_PASSWORD")
        if not self.project:
            self.project = os.environ.get("JVCS_PROJECT")

    def _montar_args_base(self) -> None:
        """Construi a lista base de argumentos para todas as invocacoes."""
        args: List[str] = []

        if self.server:
            args.extend([self.server])

        if self.user:
            args.extend(["-user", self.user])
        if self.password:
            args.extend(["-password", self.password])
        if self.project:
            args.extend(["-project", self.project])

        self._base_args = args

    # ------------------------------------------------------------------ #
    # Executor de baixo nivel
    # ------------------------------------------------------------------ #
    def _executar(self, *args: str) -> JVCSResult:
        """Executa jvcs.exe com os argumentos fornecidos e retorna resultado."""
        comando_completo = [self.exe_path] + list(self._base_args) + list(args)
        comando_str = " ".join(f'"{a}"' if " " in a else a for a in comando_completo)

        try:
            proc = subprocess.run(
                comando_completo,
                capture_output=True,
                text=True,
                encoding="cp1252",      # Delphi XE7 console usa CP1252
                errors="replace",
                timeout=300,            # 5 minutos
            )
            return JVCSResult(
                sucesso=(proc.returncode == 0),
                codigo_saida=proc.returncode,
                comando=comando_str,
                saida=proc.stdout,
                erro=proc.stderr,
            )
        except subprocess.TimeoutExpired:
            return JVCSResult(
                sucesso=False,
                codigo_saida=-1,
                comando=comando_str,
                saida="",
                erro="Timeout excedido (5 min)",
            )
        except Exception as exc:  # pragma: no cover - defesa
            return JVCSResult(
                sucesso=False,
                codigo_saida=-2,
                comando=comando_str,
                saida="",
                erro=str(exc),
            )

    # ------------------------------------------------------------------ #
    # Comandos de consulta (listagem)
    # ------------------------------------------------------------------ #
    def list_projects(self) -> JVCSResult:
        """Lista todos os projetos no arquivo (-listprojects)."""
        return self._executar("-listprojects")

    def list_project(self, project: str, *, diffonly: bool = False,
                     newonly: bool = False, oldonly: bool = False,
                     includehidden: bool = False) -> JVCSResult:
        """Lista modulos de um projeto (-listproject <id|nome> [...])"""
        args = ["-listproject", project]
        if diffonly:
            args.append("diffonly")
        elif newonly:
            args.append("newonly")
        elif oldonly:
            args.append("oldonly")
        if includehidden:
            args.append("includehidden")
        return self._executar(*args)

    def list_locks(self, user: Optional[str] = None) -> JVCSResult:
        """Lista modulos travados (-listlocks [usuario|all_users])"""
        args = ["-listlocks"]
        if user:
            args.append(user)
        return self._executar(*args)

    def list_branches(self) -> JVCSResult:
        """Lista todos os branches (-listbranches). Requer BRANCHING."""
        return self._executar("-listbranches")

    # ------------------------------------------------------------------ #
    # Comandos de projeto
    # ------------------------------------------------------------------ #
    def open_project(self, project: str) -> JVCSResult:
        """Abre um projeto para operacoes subsequentes (-openproject)."""
        return self._executar("-openproject", project)

    def label_project(self, project: str, label: str,
                      crossref: bool = False) -> JVCSResult:
        """Etiqueta um projeto (-labelproject <id|nome> <label> [crossref])"""
        args = ["-labelproject", project, label]
        if crossref:
            args.append("crossref")
        return self._executar(*args)

    # ------------------------------------------------------------------ #
    # Comandos de modulo
    # ------------------------------------------------------------------ #
    def checkout(self, module: str) -> JVCSResult:
        """Faz checkout de um modulo (-checkout <nome|id>)."""
        return self._executar("-checkout", module)

    def checkin(self, module: str, comment: str = "") -> JVCSResult:
        """Faz checkin de um modulo (-checkin <nome|id> [comentario])."""
        args = ["-checkin", module]
        if comment:
            args.append(comment)
        return self._executar(*args)

    def undo_checkout(self, module: str, noprompt: bool = False) -> JVCSResult:
        """Desfaz checkout (-undocheckout <nome|id> [noprompt])."""
        args = ["-undocheckout", module]
        if noprompt:
            args.append("noprompt")
        return self._executar(*args)

    def get_module(self, module: str, *,
                   revision: Optional[str] = None,
                   dest: Optional[str] = None,
                   noprompt: bool = False) -> JVCSResult:
        """Baixa um modulo (-getmodule <nome|id> [rev=x.y] [dest=...] [noprompt])"""
        args = ["-getmodule", module]
        if revision:
            args.append(f"rev={revision}")
        if dest:
            args.append(f'dest="{dest}"')
        if noprompt:
            args.append("noprompt")
        return self._executar(*args)

    # ------------------------------------------------------------------ #
    # Sincronizacao
    # ------------------------------------------------------------------ #
    def sync_project(self, project: str, *,
                     noprompt: bool = False,
                     mode: str = "stamp",      # 'stamp' | 'crc' | 'RO'
                     crossref: bool = False,
                     includehidden: bool = False,
                     deletehidden: bool = False,
                     extexitcode: bool = False,
                     label: Optional[str] = None) -> JVCSResult:
        """
        Sincroniza um projeto (-syncproject <id|nome> [opcoes]).

        Parametros
        ----------
        project : str
            Nome ou ID do projeto.
        noprompt : bool
            Nao pede confirmacao para sobrescrever/criar.
        mode : str
            'stamp' (padrao), 'crc' ou 'RO'.
        crossref : bool
            Inclui projetos cross-reference.
        includehidden / deletehidden : bool
            Inclui ou deleta modulos ocultos.
        extexitcode : bool
            Retorna codigo 3 se nada foi sincronizado.
        label : str, opcional
            Restaura projeto para a etiqueta informada.
        """
        args = ["-syncproject", project]

        if noprompt:
            args.append("noprompt")
        args.append(mode)  # stamp | crc | RO

        if crossref:
            args.append("crossref")
        if includehidden:
            args.append("includehidden")
        elif deletehidden:
            args.append("deletehidden")
        if extexitcode:
            args.append("extexitcode")
        if label:
            args.append(f'label="{label}"')

        return self._executar(*args)

    def sync_project_group(self, group: str, **kwargs) -> JVCSResult:
        """Sincroniza um grupo de projetos (-syncprojectgroup). Mesmas opcoes de sync_project."""
        args = ["-syncprojectgroup", group]

        if kwargs.get("noprompt"):
            args.append("noprompt")
        args.append(kwargs.get("mode", "stamp"))

        if kwargs.get("crossref"):
            args.append("crossref")
        if kwargs.get("includehidden"):
            args.append("includehidden")
        elif kwargs.get("deletehidden"):
            args.append("deletehidden")
        if kwargs.get("extexitcode"):
            args.append("extexitcode")
        if kwargs.get("label"):
            args.append(f'label="{kwargs["label"]}"')

        return self._executar(*args)

    # ------------------------------------------------------------------ #
    # Utilitarios
    # ------------------------------------------------------------------ #
    def help(self, command: Optional[str] = None) -> JVCSResult:
        """Exibe ajuda (-help [comando])."""
        if command:
            return self._executar("-help", command)
        return self._executar("-help")

    def exit(self) -> JVCSResult:
        """Encerra sessao interativa (-exit)."""
        return self._executar("-exit")

    def parse_modules_from_list(self, resultado: JVCSResult) -> List[Dict[str, str]]:
        """
        Tenta extrair modulos da saida de -listproject ou -listlocks.
        Retorna lista de dicionarios com campos identificaveis.
        Nota: o formato exato depende da versao do servidor.
        """
        modulos: List[Dict[str, str]] = []
        linhas = resultado.linhas

        # Pular cabecalho e separador
        inicio = 0
        for i, linha in enumerate(linhas):
            if "=" in linha and len(linha) > 10:
                inicio = i + 1
                break

        for linha in linhas[inicio:]:
            partes = linha.split()
            if len(partes) < 3:
                continue
            modulo: Dict[str, str] = {}
            # Tentativa heurística: colunas sao separadas por espacos
            # Ajuste conforme necessario para seu servidor
            modulo["id"] = partes[0] if partes[0].isdigit() else ""
            modulos.append(modulo)

        return modulos


# ---------------------------------------------------------------------- #
# Execucao direta via linha de comando
# ---------------------------------------------------------------------- #
def _main() -> int:
    import argparse

    parser = argparse.ArgumentParser(
        description="JVCS Console Wrapper (Windows)"
    )
    sub = parser.add_subparsers(dest="comando")

    sub.add_parser("listprojects", help="Lista todos os projetos")
    p_list = sub.add_parser("listproject", help="Lista modulos de um projeto")
    p_list.add_argument("projeto")
    p_list.add_argument("--diffonly", action="store_true")
    p_list.add_argument("--newonly", action="store_true")
    p_list.add_argument("--oldonly", action="store_true")
    p_list.add_argument("--includehidden", action="store_true")

    p_locks = sub.add_parser("listlocks", help="Lista modulos travados")
    p_locks.add_argument("usuario", nargs="?", default=None)

    sub.add_parser("listbranches", help="Lista branches (requer BRANCHING)")

    p_open = sub.add_parser("openproject", help="Abre um projeto")
    p_open.add_argument("projeto")

    p_checkout = sub.add_parser("checkout", help="Checkout de modulo")
    p_checkout.add_argument("modulo")

    p_checkin = sub.add_parser("checkin", help="Checkin de modulo")
    p_checkin.add_argument("modulo")
    p_checkin.add_argument("comentario", nargs="?", default="")

    p_undo = sub.add_parser("undocheckout", help="Desfaz checkout")
    p_undo.add_argument("modulo")
    p_undo.add_argument("--noprompt", action="store_true")

    p_get = sub.add_parser("getmodule", help="Baixa modulo")
    p_get.add_argument("modulo")
    p_get.add_argument("--rev", default=None)
    p_get.add_argument("--dest", default=None)
    p_get.add_argument("--noprompt", action="store_true")

    p_sync = sub.add_parser("syncproject", help="Sincroniza projeto")
    p_sync.add_argument("projeto")
    p_sync.add_argument("--noprompt", action="store_true")
    p_sync.add_argument("--mode", default="stamp", choices=["stamp", "crc", "RO"])
    p_sync.add_argument("--crossref", action="store_true")
    p_sync.add_argument("--includehidden", action="store_true")
    p_sync.add_argument("--deletehidden", action="store_true")
    p_sync.add_argument("--extexitcode", action="store_true")
    p_sync.add_argument("--label", default=None)

    p_label = sub.add_parser("labelproject", help="Etiqueta projeto")
    p_label.add_argument("projeto")
    p_label.add_argument("etiqueta")
    p_label.add_argument("--crossref", action="store_true")

    p_help = sub.add_parser("help", help="Ajuda")
    p_help.add_argument("comando", nargs="?", default=None)

    sub.add_parser("exit", help="Encerra sessao")

    args = parser.parse_args()

    if not args.comando:
        parser.print_help()
        return 1

    jvcs = JVCSWrapper()
    resultado: JVCSResult

    if args.comando == "listprojects":
        resultado = jvcs.list_projects()
    elif args.comando == "listproject":
        resultado = jvcs.list_project(
            args.projeto,
            diffonly=args.diffonly,
            newonly=args.newonly,
            oldonly=args.oldonly,
            includehidden=args.includehidden,
        )
    elif args.comando == "listlocks":
        resultado = jvcs.list_locks(args.usuario)
    elif args.comando == "listbranches":
        resultado = jvcs.list_branches()
    elif args.comando == "openproject":
        resultado = jvcs.open_project(args.projeto)
    elif args.comando == "checkout":
        resultado = jvcs.checkout(args.modulo)
    elif args.comando == "checkin":
        resultado = jvcs.checkin(args.modulo, args.comentario)
    elif args.comando == "undocheckout":
        resultado = jvcs.undo_checkout(args.modulo, args.noprompt)
    elif args.comando == "getmodule":
        resultado = jvcs.get_module(
            args.modulo,
            revision=args.rev,
            dest=args.dest,
            noprompt=args.noprompt,
        )
    elif args.comando == "syncproject":
        resultado = jvcs.sync_project(
            args.projeto,
            noprompt=args.noprompt,
            mode=args.mode,
            crossref=args.crossref,
            includehidden=args.includehidden,
            deletehidden=args.deletehidden,
            extexitcode=args.extexitcode,
            label=args.label,
        )
    elif args.comando == "labelproject":
        resultado = jvcs.label_project(args.projeto, args.etiqueta, args.crossref)
    elif args.comando == "help":
        resultado = jvcs.help(args.comando)
    elif args.comando == "exit":
        resultado = jvcs.exit()
    else:  # pragma: no cover
        parser.print_help()
        return 1

    print(resultado.saida, end="")
    if resultado.erro:
        print(resultado.erro, file=sys.stderr, end="")
    return 0 if resultado.sucesso else 1


if __name__ == "__main__":
    sys.exit(_main())