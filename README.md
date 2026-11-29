# ⚙️ script-correcao — Automático Universal para C

Ferramenta de linha de comando desenvolvida em **Shell Script (Bash)** para automatizar a compilação, validação de interfaces e correção de exercícios em **linguagem C** (ideal para disciplinas de Programação I e II na UFES).

## ✨ Funcionalidades

- **Universal e Plug-and-Play:** Detecta automaticamente o nome do exercício pela pasta atual e suporta diferentes padrões de arquivos de teste (`testes/caso1` + `saidas/out1` ou `testes/*.in` + `saidas/*.out`).
- **Validação de Assinaturas (`assinaturas.txt`):** Verifica se o código respeita os protótipos obrigatórios definidos pelo professor antes de compilar.
- **Proteção contra Loops Infinitos e Falhas:** Limita o tempo de execução por caso de teste (`timeout`) e identifica erros de execução (*Segmentation Fault*, códigos de saída diferentes de zero).
- **Cronômetro de Execução:** Mede e exibe o tempo de execução em milissegundos de cada caso de teste.
- **Boletim Consolidado sem Duplicatas:** Gera e atualiza automaticamente relatórios em **`.txt`** (`notas_alunos.txt`) e **`.csv`** (`notas_alunos.csv`) prontos para planilhas.

## 📁 Estrutura do Repositório

```text
script-correcao/
├── correcoa.sh          # Script principal de correção automática
├── ponto.c              # Exemplo de exercício (Distância Euclidiana 2D)
├── testes/              # Arquivos de entrada dos casos de teste
│   ├── caso1
│   ├── caso2
│   └── caso3
└── saidas/              # Arquivos de gabarito correspondentes
    ├── out1
    ├── out2
    └── out3
```

## 🚀 Instalação Global (Linux / Ubuntu)

Para utilizar o corretor de qualquer diretório do sistema através do comando `corrigir`:

```bash
git clone https://github.com/Hydrechurgelmahoungoumbouaka/script-correcao.git
cd script-correcao
chmod +x correcao.sh
./correcao.sh "Nome aluno"
```

## 💻 Como Usar

Entre na pasta de qualquer exercício e execute:

```bash
# Modo interativo (solicita o nome do aluno)
corrigir

# Passando o nome do aluno direto no comando
corrigir -a "Hydrech Mahoungou"

# Definindo um tempo limite personalizado (ex: 3 segundos)
corrigir -t 3

# Limpando boletins (.txt/.csv) e logs antigos
corrigir --limpar

# Exibindo o menu de ajuda
corrigir --help
```

## 👨‍💻 Autor

Desenvolvido por **Hydrech Mahoungou** — Departamento de Informática (UFES).
