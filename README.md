<a id="en-us"></a>

# macOS Setup

Language: **English (en-US)** | [Português (pt-BR)](#pt-br)

## 1. Overview

`macOS-setup` is a shell-based provisioning tool that automates the configuration of a macOS machine for software development. It installs command-line utilities, GUI applications, fonts, language version managers, shell plugins, iTerm2 preferences, macOS system defaults, and configuration templates for Zsh, Vim, Git, SSH, and AWS CLI, with an optional hook for a separate private overlay repository.

## 2. Tech Stack and Architecture

- **Runtime:** Bash (`#!/usr/bin/env bash`) and Zsh (target user shell)
- **Package Management:** Homebrew (`Brewfile`), NVM (Node.js), SDKMAN! (Java), `uv` (Python)
- **Terminal and Prompt:** iTerm2 (synced XML plist), Oh My Zsh, Oh My Posh (`tokyonight_storm`), `fzf`, `zoxide`
- **Testing:** Native Bash unit test runner (`tests/run_tests.sh`) with isolated temporary `HOME` environments and mocked system binaries

### Directory Structure

```text
macOS-setup
├── AGENTS.md                       # Engineering and coding agent guidelines
├── Brewfile                        # Declarative Homebrew taps, formulas, casks, and fonts
├── LICENSE                         # MIT License
├── README.md                       # Bilingual technical documentation (en-US / pt-BR)
├── assets
│   └── cat_apple.gif               # Repository banner asset
├── install.sh                      # Interactive entrypoint and orchestrator
├── lang
│   ├── en-US.sh                    # English CLI strings
│   └── pt-BR.sh                    # Brazilian Portuguese CLI strings
├── scripts
│   ├── cleanup.sh                  # Removes unused Homebrew dependencies and cache
│   ├── pre-format-audit.sh         # Read-only pre-format audit for dirty repos, .env files, and secrets
│   ├── setup-aws.sh                # Installs AWS CLI and initializes ~/.aws templates
│   ├── setup-dotnet.sh             # Installs .NET SDK, JetBrains Rider, and dotnet-ef tool
│   ├── setup-git.sh                # Configures ~/.gitconfig and ~/.gitignore_global
│   ├── setup-homebrew.sh           # Installs Homebrew, persists brew shellenv in ~/.zprofile, runs Brewfile
│   ├── setup-iterm2.sh             # Points iTerm2 custom preferences folder to terminal/iterm2
│   ├── setup-java.sh               # Installs SDKMAN! + LTS JDK (or Zulu JDK 8) and IntelliJ IDEA
│   ├── setup-macos.sh              # Applies macOS keyboard, Dock, trackpad, and Finder defaults
│   ├── setup-node.sh               # Installs NVM, latest Node.js LTS, and global npm
│   ├── setup-private.sh            # Clones/updates a private overlay repository and runs its apply.sh
│   ├── setup-ssh.sh                # Generates ED25519 SSH key and configures macOS Keychain
│   ├── setup-terminal.sh           # Installs Oh My Zsh, plugins, and symlinks dotfiles
│   └── update.sh                   # Updates and upgrades Homebrew packages
├── templates
│   ├── aws
│   │   ├── config.example          # AWS CLI default profile configuration template
│   │   └── credentials.example     # AWS CLI credentials placeholder template
│   └── git
│       ├── .gitconfig              # Global Git configuration template (includes ~/.gitconfig.local)
│       └── .gitignore_global       # Global Git ignore rules
├── terminal
│   ├── .vimrc                      # Vim configuration with macOS clipboard integration
│   ├── .zshrc                      # Zsh initialization template (with optional *.private.sh hooks)
│   ├── aliases.sh                  # Navigation, Git, and utility aliases
│   ├── exports.sh                  # Default environment variables
│   └── iterm2
│       └── com.googlecode.iterm2.plist # Sanitized iTerm2 XML preferences
└── tests
    ├── run_tests.sh                # Syntax verifier and test suite runner
    ├── test_install.sh             # Unit tests for install.sh language selection
    ├── test_pre_format_audit.sh    # Unit tests for pre-format-audit.sh
    ├── test_setup_dotnet.sh        # Unit tests for setup-dotnet.sh
    ├── test_setup_git.sh           # Unit tests for setup-git.sh
    ├── test_setup_homebrew.sh      # Unit tests for setup-homebrew.sh
    ├── test_setup_iterm2.sh        # Unit tests for setup-iterm2.sh
    ├── test_setup_java.sh          # Unit tests for setup-java.sh
    ├── test_setup_macos.sh         # Unit tests for setup-macos.sh
    ├── test_setup_private.sh       # Unit tests for setup-private.sh
    ├── test_setup_ssh.sh           # Unit tests for setup-ssh.sh
    └── test_setup_terminal.sh      # Unit tests for setup-terminal.sh
```

## 3. Prerequisites and Environment Variables

### Prerequisites

- macOS on Apple Silicon (`/opt/homebrew` prefix)
- Xcode Command Line Tools (`xcode-select --install`)
- Active internet connection for Homebrew, Oh My Zsh, and SDKMAN! downloads

### Environment Variables

| Variable | Required | Default | Description |
| :--- | :--- | :--- | :--- |
| `ROOT` | No | Repository root directory | Base path used by child scripts to locate templates and configs |
| `SETUP_LANG` | No | `en-US` | Installer display language (`en-US` or `pt-BR`) |
| `BOTH_OPTION` | No | `0` | Internal flag (`1` when installing both Java and .NET stacks) |
| `USER_EMAIL` | No | Prompted interactively | Email address associated with the generated ED25519 SSH key |
| `JAVA_SDKMAN_VERSION` | No | SDKMAN! default LTS | Optional specific SDKMAN! Java identifier to install in `setup-java.sh` |
| `PRIVATE_SETUP_REPO` | No | Prompted interactively | SSH URL of an optional private overlay repository containing `apply.sh` |
| `PRIVATE_SETUP_DIR` | No | `$HOME/Developer/macOS-setup-private` | Local clone destination for the private overlay repository |
| `PROJECTS_DIR` | No | `$HOME/Developer` | Target workspace directory scanned by `scripts/pre-format-audit.sh` |

## 4. Setup, Development, and Verification Commands

### Pre-Format Audit (Run Before Wiping macOS)

Scan your workspace for uncommitted Git changes, unpushed branches, non-Git directories, local `.env` files, and sensitive home files:

```bash
./scripts/pre-format-audit.sh
```

### Clone and Execute Installer

```bash
mkdir -p ~/Developer
cd ~/Developer
git clone https://github.com/joao-m-csilva/macOS-setup.git
cd macOS-setup
./install.sh
```

### Run Individual Modules

```bash
./scripts/setup-homebrew.sh
./scripts/setup-terminal.sh
./scripts/setup-iterm2.sh
./scripts/setup-macos.sh
./scripts/setup-git.sh
./scripts/setup-node.sh
./scripts/setup-aws.sh
./scripts/setup-java.sh
./scripts/setup-dotnet.sh
./scripts/setup-ssh.sh your-email@example.com
./scripts/setup-private.sh git@github.com:your-user/macOS-setup-private.git
```

### Verification and Automated Tests

Run syntax checks and the automated unit test suite:

```bash
chmod +x tests/*.sh
./tests/run_tests.sh
```

## 5. Module Specifications

### Terminal & iTerm2 Synchronization (`scripts/setup-terminal.sh`, `scripts/setup-iterm2.sh`)

- Installs **Oh My Zsh** unattended if `~/.oh-my-zsh` is absent and clones `zsh-autosuggestions` and `zsh-syntax-highlighting` into `~/.oh-my-zsh/custom/plugins`.
- Creates symbolic links (`ln -sf`) from `terminal/exports.sh` and `terminal/aliases.sh` to `~/.config/terminal/`, and from `terminal/.vimrc` to `~/.vimrc` (backing up any pre-existing regular file to `~/.vimrc.backup`).
- Configures iTerm2 (`PrefsCustomFolder` and `LoadPrefsFromCustomFolder`) to load and save preferences directly from `terminal/iterm2/com.googlecode.iterm2.plist`.

### macOS System Preferences (`scripts/setup-macos.sh`)

- Configures fast keyboard repeat rates (`KeyRepeat = 2`, `InitialKeyRepeat = 15`) and disables smart quotes and smart dashes.
- Configures Dock (`autohide = true`, `tilesize = 57`, bottom orientation), Trackpad (`Clicking = true`, natural scrolling disabled), and Finder (`AppleShowAllExtensions`, `ShowPathbar`, `ShowStatusBar`), then restarts `Dock` and `Finder`.

### SSH Key, Keychain, and Private Overlay (`scripts/setup-ssh.sh`, `scripts/setup-private.sh`)

- Generates an `ed25519` key at `~/.ssh/id_ed25519` if none exists, writes `AddKeysToAgent yes`, `UseKeychain yes`, and `IdentityFile` into `~/.ssh/config` with `600` permissions, loads the key into the macOS Keychain, and copies the public key to the clipboard.
- After registering the public key in GitHub (`ssh -T git@github.com`), `scripts/setup-private.sh` clones or updates a private overlay repository and runs its `apply.sh` script to install private casks, `~/.gitconfig.local`, `~/.config/terminal/*.private.sh`, and personal workspace files. Never commit raw secrets (`~/.aws/credentials`, private SSH keys, or `.env` files) even to a private repository.

### AWS CLI Setup (`scripts/setup-aws.sh`)

- Installs `awscli` if missing and copies `config.example` and `credentials.example` to `~/.aws/` without overwriting existing credentials.
- Verify installation and credentials:

```bash
aws --version
aws configure
aws sts get-caller-identity
```

## 6. Deployment

This repository runs directly on target macOS workstations. To apply updates on an already provisioned machine:

```bash
git pull --rebase
./scripts/setup-homebrew.sh
./scripts/setup-terminal.sh
./scripts/setup-iterm2.sh
./scripts/update.sh
./scripts/cleanup.sh
```

---

<a id="pt-br"></a>

# macOS Setup

Idioma: [English (en-US)](#en-us) | **Português (pt-BR)**

## 1. Visão Geral

`macOS-setup` é uma ferramenta de provisionamento em shell que automatiza a configuração de uma máquina macOS para desenvolvimento de software. Ela instala utilitários de linha de comando, aplicações gráficas, fontes, gerenciadores de versão de linguagens, plugins de shell, preferências do iTerm2, padrões de sistema do macOS e templates de configuração para Zsh, Vim, Git, SSH e AWS CLI, com um hook opcional para um repositório privado separado.

## 2. Stack Tecnológica e Arquitetura

- **Runtime:** Bash (`#!/usr/bin/env bash`) e Zsh (shell alvo do usuário)
- **Gerenciamento de Pacotes:** Homebrew (`Brewfile`), NVM (Node.js), SDKMAN! (Java), `uv` (Python)
- **Terminal e Prompt:** iTerm2 (plist XML sincronizado), Oh My Zsh, Oh My Posh (`tokyonight_storm`), `fzf`, `zoxide`
- **Testes:** Executor nativo de testes unitários em Bash (`tests/run_tests.sh`) com ambientes `HOME` temporários isolados e binários de sistema simulados

### Estrutura de Diretórios

```text
macOS-setup
├── AGENTS.md                       # Diretrizes de engenharia e agentes de código
├── Brewfile                        # Taps, fórmulas, casks e fontes declarativas do Homebrew
├── LICENSE                         # Licença MIT
├── README.md                       # Documentação técnica bilíngue (en-US / pt-BR)
├── assets
│   └── cat_apple.gif               # Asset de banner do repositório
├── install.sh                      # Ponto de entrada interativo e orquestrador
├── lang
│   ├── en-US.sh                    # Textos de CLI em inglês
│   └── pt-BR.sh                    # Textos de CLI em português brasileiro
├── scripts
│   ├── cleanup.sh                  # Remove dependências não utilizadas e cache do Homebrew
│   ├── pre-format-audit.sh         # Auditoria pré-formatação somente-leitura (repos sujos, .env e segredos)
│   ├── setup-aws.sh                # Instala o AWS CLI e inicializa templates em ~/.aws
│   ├── setup-dotnet.sh             # Instala o SDK do .NET, JetBrains Rider e a ferramenta dotnet-ef
│   ├── setup-git.sh                # Configura ~/.gitconfig e ~/.gitignore_global
│   ├── setup-homebrew.sh           # Instala o Homebrew, persiste brew shellenv em ~/.zprofile e executa Brewfile
│   ├── setup-iterm2.sh             # Aponta a pasta de preferências do iTerm2 para terminal/iterm2
│   ├── setup-java.sh               # Instala SDKMAN! + JDK LTS (ou Zulu JDK 8) e IntelliJ IDEA
│   ├── setup-macos.sh              # Aplica preferências de teclado, Dock, trackpad e Finder do macOS
│   ├── setup-node.sh               # Instala NVM, Node.js LTS mais recente e npm global
│   ├── setup-private.sh            # Clona/atualiza repositório privado de overlay e executa apply.sh
│   ├── setup-ssh.sh                # Gera chave SSH ED25519 e configura o Keychain do macOS
│   ├── setup-terminal.sh           # Instala Oh My Zsh, plugins e cria symlinks de dotfiles
│   └── update.sh                   # Atualiza pacotes do Homebrew
├── templates
│   ├── aws
│   │   ├── config.example          # Template de configuração de perfil padrão do AWS CLI
│   │   └── credentials.example     # Template de credenciais do AWS CLI
│   └── git
│       ├── .gitconfig              # Template de configuração global do Git (inclui ~/.gitconfig.local)
│       └── .gitignore_global       # Regras globais de ignore do Git
├── terminal
│   ├── .vimrc                      # Configuração do Vim integrada ao clipboard do macOS
│   ├── .zshrc                      # Template de inicialização do Zsh (com hooks opcionais *.private.sh)
│   ├── aliases.sh                  # Aliases de navegação, Git e utilitários
│   ├── exports.sh                  # Variáveis de ambiente padrão
│   └── iterm2
│       └── com.googlecode.iterm2.plist # Preferências XML sanitizadas do iTerm2
└── tests
    ├── run_tests.sh                # Verificador de sintaxe e executor da suíte de testes
    ├── test_install.sh             # Testes unitários para seleção de idioma do install.sh
    ├── test_pre_format_audit.sh    # Testes unitários para pre-format-audit.sh
    ├── test_setup_dotnet.sh        # Testes unitários para setup-dotnet.sh
    ├── test_setup_git.sh           # Testes unitários para setup-git.sh
    ├── test_setup_homebrew.sh      # Testes unitários para setup-homebrew.sh
    ├── test_setup_iterm2.sh        # Testes unitários para setup-iterm2.sh
    ├── test_setup_java.sh          # Testes unitários para setup-java.sh
    ├── test_setup_macos.sh         # Testes unitários para setup-macos.sh
    ├── test_setup_private.sh       # Testes unitários para setup-private.sh
    ├── test_setup_ssh.sh           # Testes unitários para setup-ssh.sh
    └── test_setup_terminal.sh      # Testes unitários para setup-terminal.sh
```

## 3. Pré-requisitos e Variáveis de Ambiente

### Pré-requisitos

- macOS em Apple Silicon (prefixo `/opt/homebrew`)
- Xcode Command Line Tools (`xcode-select --install`)
- Conexão ativa com a internet para downloads do Homebrew, Oh My Zsh e SDKMAN!

### Variáveis de Ambiente

| Variável | Obrigatória | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `ROOT` | Não | Diretório raiz do repositório | Caminho base usado pelos scripts filhos para localizar templates e configs |
| `SETUP_LANG` | Não | `en-US` | Idioma de exibição do instalador (`en-US` ou `pt-BR`) |
| `BOTH_OPTION` | Não | `0` | Flag interna (`1` ao instalar ambos os ambientes Java e .NET) |
| `USER_EMAIL` | Não | Solicitado via prompt | Endereço de e-mail vinculado à chave SSH ED25519 gerada |
| `JAVA_SDKMAN_VERSION` | Não | LTS padrão do SDKMAN! | Identificador específico de JDK no SDKMAN! para o `setup-java.sh` |
| `PRIVATE_SETUP_REPO` | Não | Solicitado via prompt | URL SSH de um repositório privado opcional contendo `apply.sh` |
| `PRIVATE_SETUP_DIR` | Não | `$HOME/Developer/macOS-setup-private` | Diretório local de clone do repositório privado de overlay |
| `PROJECTS_DIR` | Não | `$HOME/Developer` | Diretório de projetos analisado por `scripts/pre-format-audit.sh` |

## 4. Comandos de Configuração, Desenvolvimento e Verificação

### Auditoria Pré-Formatação (Executar Antes de Formatar o macOS)

Analise seu workspace em busca de alterações Git não commitadas, branches sem push, diretórios sem Git, arquivos `.env` locais e arquivos sensíveis na pasta home:

```bash
./scripts/pre-format-audit.sh
```

### Clonar e Executar o Instalador

```bash
mkdir -p ~/Developer
cd ~/Developer
git clone https://github.com/joao-m-csilva/macOS-setup.git
cd macOS-setup
./install.sh
```

### Executar Módulos Individualmente

```bash
./scripts/setup-homebrew.sh
./scripts/setup-terminal.sh
./scripts/setup-iterm2.sh
./scripts/setup-macos.sh
./scripts/setup-git.sh
./scripts/setup-node.sh
./scripts/setup-aws.sh
./scripts/setup-java.sh
./scripts/setup-dotnet.sh
./scripts/setup-ssh.sh seu-email@exemplo.com
./scripts/setup-private.sh git@github.com:seu-usuario/macOS-setup-private.git
```

### Verificação e Testes Automatizados

Execute a validação de sintaxe e a suíte de testes unitários automatizados:

```bash
chmod +x tests/*.sh
./tests/run_tests.sh
```

## 5. Especificação dos Módulos

### Sincronização do Terminal e iTerm2 (`scripts/setup-terminal.sh`, `scripts/setup-iterm2.sh`)

- Instala o **Oh My Zsh** de forma não interativa caso `~/.oh-my-zsh` não exista e clona `zsh-autosuggestions` e `zsh-syntax-highlighting` em `~/.oh-my-zsh/custom/plugins`.
- Cria links simbólicos (`ln -sf`) de `terminal/exports.sh` e `terminal/aliases.sh` para `~/.config/terminal/`, e de `terminal/.vimrc` para `~/.vimrc` (criando backup em `~/.vimrc.backup` caso já exista um arquivo regular).
- Configura o iTerm2 (`PrefsCustomFolder` e `LoadPrefsFromCustomFolder`) para carregar e salvar preferências diretamente em `terminal/iterm2/com.googlecode.iterm2.plist`.

### Preferências do Sistema macOS (`scripts/setup-macos.sh`)

- Configura taxa rápida de repetição do teclado (`KeyRepeat = 2`, `InitialKeyRepeat = 15`) e desativa aspas e travessões inteligentes.
- Configura Dock (`autohide = true`, `tilesize = 57`, orientação inferior), Trackpad (`Clicking = true`, rolagem natural desativada) e Finder (`AppleShowAllExtensions`, `ShowPathbar`, `ShowStatusBar`), reiniciando `Dock` e `Finder` ao final.

### Chave SSH, Keychain e Overlay Privado (`scripts/setup-ssh.sh`, `scripts/setup-private.sh`)

- Gera uma chave `ed25519` em `~/.ssh/id_ed25519` caso não exista, grava `AddKeysToAgent yes`, `UseKeychain yes` e `IdentityFile` em `~/.ssh/config` com permissão `600`, carrega a chave no Keychain do macOS e copia a chave pública para a área de transferência.
- Após cadastrar a chave pública no GitHub (`ssh -T git@github.com`), `scripts/setup-private.sh` clona ou atualiza um repositório privado de overlay e executa seu `apply.sh` para instalar casks pessoais, `~/.gitconfig.local`, `~/.config/terminal/*.private.sh` e arquivos pessoais de workspace. Nunca versione credenciais brutas (`~/.aws/credentials`, chaves SSH privadas ou arquivos `.env`) mesmo em repositórios privados.

### Configuração do AWS CLI (`scripts/setup-aws.sh`)

- Instala o `awscli` caso ausente e copia `config.example` e `credentials.example` para `~/.aws/` sem sobrescrever credenciais existentes.
- Verifique a instalação e as credenciais:

```bash
aws --version
aws configure
aws sts get-caller-identity
```

## 6. Implantação

Este repositório é executado diretamente nas estações de trabalho macOS alvo. Para aplicar atualizações em uma máquina já configurada:

```bash
git pull --rebase
./scripts/setup-homebrew.sh
./scripts/setup-terminal.sh
./scripts/setup-iterm2.sh
./scripts/update.sh
./scripts/cleanup.sh
```
