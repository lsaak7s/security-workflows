# 🔒 Security Workflows Reutilizáveis

Workflows de segurança prontos para usar em **qualquer projeto Node.js/TypeScript** no GitHub Actions.

---

## 🚀 Uso Rápido

Crie **um único arquivo** no seu projeto:

```yaml
# .github/workflows/security.yml
name: Security
on: [push, pull_request]

jobs:
  security:
    uses: lsaak7s/security-workflows/.github/workflows/reusable-security.yml@main
    secrets: inherit
```

**Pronto.** Toda vez que você fizer push ou abrir PR, roda:
- ✅ `npm audit` (vulnerabilidades em dependências)
- ✅ `gitleaks` (segredos no código/histórico)
- ✅ `CodeQL` (análise estática de segurança - JS/TS)
- ✅ `depcheck` (dependências não usadas)

---

## ⚙️ Personalização (Opcional)

```yaml
jobs:
  security:
    uses: lsaak7s/security-workflows/.github/workflows/reusable-security.yml@main
    secrets: inherit
    with:
      node-version: '20'           # Node version (default: '20')
      audit-level: 'high'          # low | moderate | high | critical | none
      run-sast: true               # Rodar CodeQL (default: true)
      run-secrets: true            # Rodar gitleaks (default: true)
      run-depcheck: true           # Verificar deps não usadas (default: true)
      fail-on-audit: true          # Falhar se achar vuln (default: true)
```

### Exemplos

**Só auditoria de deps (rápido):**
```yaml
with:
  audit-level: 'moderate'
  run-sast: false
  run-secrets: false
  run-depcheck: false
```

**Máximo rigor (produção):**
```yaml
with:
  audit-level: 'high'
  run-sast: true
  run-secrets: true
  run-depcheck: true
  fail-on-audit: true
```

**Desenvolvimento (só avisa, não falha):**
```yaml
with:
  audit-level: 'moderate'
  fail-on-audit: false
```

---

## 📋 O que cada check faz

| Job | Ferramenta | O que detecta |
|-----|------------|---------------|
| **dependency-audit** | `npm audit` | Vulnerabilidades conhecidas (CVE) em `package-lock.json` |
| **secret-scan** | `gitleaks` | API keys, tokens, passwords, chaves privadas no código/histórico |
| **sast** | `CodeQL` | SQLi, XSS, path traversal, RCE, hardcoded secrets, etc. |
| **depcheck** | `depcheck` | Pacotes instalados mas não importados em lugar nenhum |

---

## 🔐 Segredos Necessários

O workflow usa `secrets: inherit` — passa automaticamente o `GITHUB_TOKEN` do seu repo. **Nenhum segredo extra necessário.**

Para CodeQL em repos privados: ative **GitHub Advanced Security** (grátis para públicos, pago para privados).

---

## 📦 Atualizações Automáticas

Como é um **reusable workflow**, quando eu melhorar este repo, **todos os seus projetos herdam na hora** — sem você mudar nada.

Acompanhe releases aqui: [Releases](https://github.com/lsaak7s/security-workflows/releases)

---

## 🛠️ Adicionando em Projetos Existentes

```bash
# 1. Crie a pasta (se não existe)
mkdir -p .github/workflows

# 2. Crie o arquivo
cat > .github/workflows/security.yml << 'EOF'
name: Security
on: [push, pull_request]

jobs:
  security:
    uses: lsaak7s/security-workflows/.github/workflows/reusable-security.yml@main
    secrets: inherit
EOF

# 3. Commit e push
git add .github/workflows/security.yml
git commit -m "chore: add reusable security workflow"
git push
```

---

## 📄 Licença

MIT — Use livremente em projetos pessoais e comerciais.

---

**Autor:** [@lsaak7s](https://github.com/lsaak7s) — Isaac Alves