# 🧰 Dev Sandbox — Ambiente de desenvolvimento padronizado

Container Ubuntu 24.04 preparado para desenvolvimento em time.

**Segurança primeiro:** non-root, rootfs read-only, todas as capabilities removidas, sem sudo, sem escalação de privilégios.

## Stack

| Componente | O que é |
|---|---|
| **Ubuntu 24.04** | Base estável |
| **Bash + Starship** | Shell com prompt rico e performático |
| **Mise** | Gerenciador de runtimes (Node, Python, Go, Java, Rust — instala sob demanda por projeto) |
| **GitHub CLI** | PRs, issues, Actions direto do terminal |
| **Docker CLI** | Build de imagens (socket bind do host) |
| **gh + jq + ripgrep + fd-find + htop + tree** | Ferramentas do dia a dia |

## Requisitos

- Docker Engine ou Docker Desktop
- Docker Compose v2

## Configuração rápida

```bash
# 1. Copie e ajuste o .env
cp .env.example .env

# 2. Edite WORKSPACE_ROOT no .env (pasta dos seus projetos)

# 3. Build + start
docker compose up -d --build

# 4. Entre no container
docker compose exec sandbox bash
```

## Runtimes (via Mise)

Cada projeto define suas versões num `.mise.toml` na raiz:

```toml
[tools]
node = "20"
python = "3.12"
go = "1.22"
```

Dentro do container, na pasta do projeto:

```bash
mise install     # Instala as versões definidas
mise exec -- node --version
```

## Montagens

| Host | Container | Modo |
|---|---|---|
| `$WORKSPACE_ROOT` | `/workspace` | rw |
| `~/.ssh` | `~dev/.ssh` | ro |
| `~/.aws` | `~dev/.aws` | ro |
| Volume nomeado `sandbox-home` | `/home/dev` | rw (persistente) |

> O volume `sandbox-home` persiste configurações do shell, instalações do mise e histórico entre restart.

## 🔒 Modelo de segurança

| Camada | O que faz |
|---|---|
| **Usuário não-root** | Container roda como `dev`, nunca como root |
| **Sem sudo** | Sem setuid binaries de escalação |
| **rootfs read-only** | Nenhum processo escreve no sistema de arquivos da imagem |
| **cap_drop: ALL** | Remove **todas** as capabilities Linux |
| **cap_add seletivo** | Apenas CHOWN, DAC_OVERRIDE, FOWNER, SETUID/SETGID, SYS_PTRACE, NET_RAW |
| **no-new-privileges** | Impede escalação via setuid |
| **/tmp em RAM** | `tmpfs` de 256MB, sem execução, sem suid |
| **Resource limits** | CPU e memória limitados por container |

### Por que não tem sudo?

O container já vem com tudo que o time precisa. Runtimes não ficam fixos na imagem — o **mise** instala sob demanda no home persistente. Se precisar de uma nova ferramenta de sistema, atualiza o `Dockerfile` e rebuilda. Isso garante que **todo mundo tem o mesmo ambiente**.

### Uso do Docker

Se precisar buildar imagens de dentro do container, adicione no `compose.yaml`:

```yaml
volumes:
  - /var/run/docker.sock:/var/run/docker.sock:ro
```

> **⚠️** Montar o socket do Docker reduz o isolamento. Use consciente do risco.

## Personalização

A configuração do bash fica em `bashrc/.bashrc.d/`:

```
bashrc/
├── .bashrc              # Entry point, carrega .bashrc.d/*
└── .bashrc.d/
    ├── 00-starship.sh   # Starship init
    ├── 10-aliases.sh    # Aliases (ll, gst, gco, etc.)
    └── 20-mise.sh       # Mise init
```

Modifique os arquivos e rebuilda:

```bash
docker compose up -d --build
```

## Variáveis de ambiente

| Variável | Default | Descrição |
|---|---|---|
| `DEV_USER` | `dev` | Nome do usuário no container |
| `DEV_UID` | `1000` | UID do usuário |
| `DEV_GID` | `1000` | GID do usuário |
| `WORKSPACE_ROOT` | `~/projects` | Pasta de projetos montada em `/workspace` |
| `DEV_CPUS` | `2` | Limite de CPUs |
| `DEV_MEMORY` | `4G` | Limite de memória |
| `TZ` | `America/Sao_Paulo` | Timezone |
| `LANG` / `LC_ALL` | `en_US.UTF-8` | Locale |
