#!/usr/bin/env bash
# Prepara un equipo Arch Linux / Omarchy para trabajar en Céntimo.
# Uso: bash setup-arch.sh            (instala y clona)
#      bash setup-arch.sh --start    (además levanta Supabase local)
# Es idempotente: puedes ejecutarlo varias veces sin romper nada.
set -euo pipefail

GH_USER="Spacewalker-100"
GIT_NAME="Spacewalker-100"
GIT_EMAIL="58196947+Spacewalker-100@users.noreply.github.com"
BASE_DIR="${HOME}/proyectos"
START_SUPABASE="${1:-}"

paso() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
ok()   { printf '\033[1;32m  ✓ %s\033[0m\n' "$*"; }
aviso(){ printf '\033[1;33m  ! %s\033[0m\n' "$*"; }

[ "$(id -u)" -eq 0 ] && { echo "No ejecutes este script como root; pedirá sudo cuando lo necesite."; exit 1; }
command -v pacman >/dev/null || { echo "Este script es para Arch Linux / Omarchy (no se encontró pacman)."; exit 1; }

# 1. Paquetes base -----------------------------------------------------------
paso "Paquetes base (git, github-cli, docker, base-devel)"
sudo pacman -S --needed --noconfirm git github-cli docker docker-compose docker-buildx base-devel curl
ok "Paquetes base listos"

# 2. Node.js -----------------------------------------------------------------
paso "Node.js"
if command -v mise >/dev/null; then
  mise use -g node@lts
  eval "$(mise activate bash)"
  ok "Node $(node -v) vía mise"
elif ! command -v node >/dev/null; then
  sudo pacman -S --needed --noconfirm nodejs npm
  ok "Node $(node -v) vía pacman"
else
  ok "Node $(node -v) ya instalado"
fi

# 3. Docker ------------------------------------------------------------------
paso "Docker"
sudo systemctl enable --now docker.service
NEED_RELOGIN=0
if ! id -nG "$USER" | grep -qw docker; then
  sudo usermod -aG docker "$USER"
  NEED_RELOGIN=1
  aviso "Te agregué al grupo docker: cierra sesión y vuelve a entrar para usarlo sin sudo."
fi
ok "Docker activo"

# 4. Supabase CLI ------------------------------------------------------------
paso "Supabase CLI"
if command -v supabase >/dev/null; then
  ok "Supabase CLI ya instalado ($(supabase --version))"
else
  AUR=""; command -v yay >/dev/null && AUR=yay; command -v paru >/dev/null && AUR=${AUR:-paru}
  if [ -n "$AUR" ]; then
    "$AUR" -S --needed --noconfirm supabase-bin
    ok "Supabase CLI instalado desde AUR"
  else
    aviso "No hay yay ni paru: usa 'npx supabase <comando>' o instala supabase-bin desde AUR."
  fi
fi

# 5. Claude Code -------------------------------------------------------------
paso "Claude Code"
if command -v claude >/dev/null; then
  ok "Claude Code ya instalado"
else
  curl -fsSL https://claude.ai/install.sh | bash
  ok "Claude Code instalado (ejecuta 'claude' para iniciar sesión)"
fi

# 6. Git y GitHub ------------------------------------------------------------
paso "Identidad de git y acceso a GitHub"
git config --global user.name  "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"
git config --global init.defaultBranch main
git config --global pull.rebase false
if ! gh auth status >/dev/null 2>&1; then
  aviso "Inicia sesión con la cuenta $GH_USER (se abrirá el navegador)."
  gh auth login --hostname github.com --git-protocol https --web
fi
gh auth setup-git
ok "Git configurado como $GIT_NAME <$GIT_EMAIL>"

# 7. Repositorios ------------------------------------------------------------
paso "Repositorios en $BASE_DIR"
mkdir -p "$BASE_DIR"
for repo in centimo claude-agents; do
  if [ -d "$BASE_DIR/$repo/.git" ]; then
    git -C "$BASE_DIR/$repo" pull --ff-only && ok "$repo actualizado"
  else
    git clone "https://github.com/$GH_USER/$repo.git" "$BASE_DIR/$repo" && ok "$repo clonado"
  fi
done

# 8. Agentes -----------------------------------------------------------------
paso "Agentes de Claude Code en ~/.claude/agents"
bash "$BASE_DIR/claude-agents/install.sh"
ok "Céntimo usa sus propios agentes de .claude/agents (tienen prioridad)"

# 9. Entorno de Céntimo ------------------------------------------------------
paso "Entorno de Céntimo"
cd "$BASE_DIR/centimo"
if [ ! -f .env ]; then
  cp .env.example .env && chmod 600 .env
  aviso "Creé .env desde .env.example: completa VITE_SUPABASE_ANON_KEY con lo que entrega 'supabase start'."
else
  ok ".env ya existe (no lo toqué)"
fi
if [ -f package.json ]; then
  if [ -f package-lock.json ]; then npm ci; else npm install; fi
  ok "Dependencias npm instaladas"
else
  aviso "Aún no hay package.json: se creará en la tarea T01 del MVP."
fi

if [ "$START_SUPABASE" = "--start" ] && [ -d supabase ] && command -v supabase >/dev/null; then
  if [ "$NEED_RELOGIN" -eq 1 ]; then
    aviso "Omito 'supabase start': primero cierra y abre sesión para aplicar el grupo docker."
  else
    supabase start
  fi
fi

# 10. Resumen ----------------------------------------------------------------
paso "Listo"
cat <<RESUMEN
  Proyecto:  $BASE_DIR/centimo
  Agentes:   ~/.claude/agents

  Próximos pasos:
    cd $BASE_DIR/centimo
    claude                 # parte como orquestador; siguiente tarea: ver specs/001-mvp/tasks.md
    supabase start         # cuando exista la carpeta supabase/ (Docker debe estar activo)
RESUMEN
[ "$NEED_RELOGIN" -eq 1 ] && aviso "Recuerda: cierra sesión y vuelve a entrar para usar Docker sin sudo."
exit 0
