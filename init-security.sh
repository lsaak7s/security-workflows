#!/usr/bin/env bash
# init-security.sh — Adiciona workflow de segurança reutilizável a qualquer projeto Node.js/TS
# Uso recomendado: baixe o script, revise, depois execute
#   curl -fsSL https://raw.githubusercontent.com/lsaak7s/security-workflows/main/init-security.sh -o init-security.sh
#   chmod +x init-security.sh
#   ./init-security.sh

set -euo pipefail

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() { echo -e "${BLUE}[init-security]${NC} $*"; }
ok() { echo -e "${GREEN}✅${NC} $*"; }
warn() { echo -e "${YELLOW}⚠️${NC} $*"; }
err() { echo -e "${RED}❌${NC} $*"; }

# Config
WORKFLOW_REPO="lsaak7s/security-workflows"
WORKFLOW_FILE=".github/workflows/reusable-security.yml"
TARGET_FILE=".github/workflows/security.yml"
BRANCH="main"

log "Adicionando workflow de segurança reutilizável..."
log "Fonte: ${WORKFLOW_REPO}@${BRANCH}"

# Verificar se está em um repo git
if ! git rev-parse --git-dir >/dev/null 2>&1; then
  err "Não está em um repositório Git. Rode 'git init' primeiro."
  exit 1
fi

# Verificar se package.json existe (projeto Node.js)
if [[ ! -f "package.json" ]]; then
  warn "package.json não encontrado. Tem certeza que é um projeto Node.js/TypeScript?"
  read -p "Continuar mesmo assim? (y/N) " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log "Cancelado."
    exit 0
  fi
fi

# Criar pasta .github/workflows
mkdir -p .github/workflows

# Criar o arquivo de workflow
cat > "${TARGET_FILE}" <<'EOF'
name: Security
on: [push, pull_request]

jobs:
  security:
    uses: lsaak7s/security-workflows/.github/workflows/reusable-security.yml@main
    secrets: inherit
EOF

ok "Arquivo criado: ${TARGET_FILE}"

# Mostrar conteúdo
log "Conteúdo:"
cat "${TARGET_FILE}"

echo
log "Próximos passos:"
echo "  1. git add ${TARGET_FILE}"
echo "  2. git commit -m \"chore: add reusable security workflow\""
echo "  3. git push"
echo
log "O workflow roda automaticamente em todo push/PR:"
echo "  • npm audit (vulnerabilidades)"
echo "  • gitleaks (segredos no código/histórico)"
echo "  • CodeQL (análise estática JS/TS)"
echo "  • depcheck (dependências não usadas)"
echo
log "Personalize criando .github/workflows/security.yml com inputs:"
cat <<'EOF'
jobs:
  security:
    uses: lsaak7s/security-workflows/.github/workflows/reusable-security.yml@main
    secrets: inherit
    with:
      node-version: '20'
      audit-level: 'high'
      run-sast: true
      run-secrets: true
      run-depcheck: true
      fail-on-audit: true
EOF

# Perguntar se quer commit automático
echo
read -p "Fazer commit e push agora? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
  git add "${TARGET_FILE}"
  git commit -m "chore: add reusable security workflow"
  git push
  ok "Commit e push feitos! Verifique a aba Actions no GitHub."
else
  log "Commit manual quando quiser."
fi