#!/bin/bash
export LC_ALL=C

# ==============================================================================
# SCRIPT DE CORRECAO AUTOMÁTICO UNIVERSAL - PROGRAMAÇÃO I (UFES)
# Autor: Hydrech Mahoungou
# ==============================================================================

# Cores e formatação
VERDE='\033[0;32m'
VERMELHO='\033[0;31m'
AMARELO='\033[1;33m'
CIANO='\033[0;36m'
CINZA='\033[0;90m'
NEGRITO='\033[1m'
NC='\033[0m'

# Configurações gerais
EXECUTAVEL="./.prog"
PASTA_ENTRADAS="testes"
PASTA_GABARITOS="saidas"
ARQUIVO_ASSINATURAS="assinaturas.txt"
ARQUIVO_NOTAS_GERAL="notas_alunos.txt"
ARQUIVO_CSV="notas_alunos.csv"
SAIDA_TEMP=".saida_temp.out"
LOG_COMPILACAO="erro_compilacao.log"
TIMEOUT_SEGUNDOS=5

# Captura automaticamente o nome da pasta atual como nome do exercício
EXERCICIO=$(basename "$PWD")

# Limpeza automática de arquivos temporários ao sair
trap 'rm -f "$EXECUTAVEL" "$SAIDA_TEMP"' EXIT

mostrar_ajuda() {
    echo -e "${CIANO}${NEGRITO}Corretor Automático Universal - Programação I${NC}"
    echo -e "\n${NEGRITO}Uso:${NC} ./correcao.sh [OPÇÕES]"
    echo -e "\n${NEGRITO}Opções:${NC}"
    echo -e "  -a, --aluno \"Nome\"   Define o nome do aluno direto no comando"
    echo -e "  -t, --timeout N      Define o tempo limite por teste em segundos (padrão: 5s)"
    echo -e "  -l, --limpar         Apaga notas e logs gerados anteriormente"
    echo -e "  -h, --help           Exibe esta ajuda"
    echo -e "\n${NEGRITO}Padrões de teste suportados automaticamente:${NC}"
    echo -e "  1. testes/caso1  <--> saidas/out1"
    echo -e "  2. testes/t1.in  <--> saidas/t1.out (ou testes/t1.out)"
    echo -e "  3. assinaturas.txt (Opcional: lista de protótipos obrigatórios, um por linha)"
    exit 0
}

# 1. Processamento de argumentos
ALUNO=""
while [[ "$#" -gt 0 ]]; do
    case $1 in
        -h|--help) mostrar_ajuda ;;
        -l|--limpar)
            rm -f "$ARQUIVO_NOTAS_GERAL" "$ARQUIVO_CSV" "$LOG_COMPILACAO"
            echo -e "${VERDE}✔ Arquivos de notas e logs antigos foram removidos.${NC}"
            exit 0
            ;;
        -a|--aluno) ALUNO="$2"; shift ;;
        -t|--timeout) TIMEOUT_SEGUNDOS="$2"; shift ;;
        *) ALUNO="$1" ;;
    esac
    shift
done

if [ -z "$ALUNO" ]; then
    echo -ne "${CIANO}${NEGRITO}Digite o nome completo do Aluno: ${NC}"
    read ALUNO
    [ -z "$ALUNO" ] && ALUNO="Aluno_Nao_Informado"
fi

DATA_ATUAL=$(date '+%d/%m/%Y %H:%M:%S')

# 2. Verificação de arquivos e assinaturas (opcional)
ARQUIVOS_C=$(ls *.c 2>/dev/null | tr '\n' ' ')
QTD_C=$(ls *.c 2>/dev/null | wc -l)

echo -e "\n${AMARELO}${NEGRITO}[1/4] Verificando arquivos do exercício '${EXERCICIO}'...${NC}"

INTERFACE_OK=1
if [ "$QTD_C" -eq 0 ]; then
    STATUS_COMP="FALHOU (Sem .c)"
    COMPILOU=0
    echo -e "${VERMELHO}✖ Erro: Nenhum arquivo .c encontrado na pasta atual.${NC}"
else
    # Só valida assinaturas se existir o arquivo 'assinaturas.txt' na pasta do exercício
    if [ -f "$ARQUIVO_ASSINATURAS" ]; then
        while IFS= read -r assinatura || [ -n "$assinatura" ]; do
            # Ignora linhas vazias ou comentários (#)
            assinatura=$(echo "$assinatura" | sed 's/;[[:space:]]*$//' | xargs)
            [[ -z "$assinatura" || "$assinatura" == \#* ]] && continue

            if ! grep -Fq "$assinatura" *.c; then
                echo -e "${VERMELHO}✖ VIOLAÇÃO DE INTERFACE: Assinatura ausente ou alterada -> '${assinatura}'${NC}"
                INTERFACE_OK=0
            fi
        done < "$ARQUIVO_ASSINATURAS"

        if [ "$INTERFACE_OK" -eq 1 ]; then
            echo -e "${VERDE}✔ Interfaces obrigatórias (assinaturas.txt) validadas.${NC}"
        fi
    else
        echo -e "${CINZA}• Nenhuma restrição de interface (assinaturas.txt não encontrado).${NC}"
    fi

    if [ "$INTERFACE_OK" -eq 0 ]; then
        STATUS_COMP="VIOLAÇÃO DE INTERFACE"
        COMPILOU=0
        echo -e "${VERMELHO}✖ Correção encerrada: O aluno alterou funções proibidas (Nota Zero).${NC}"
    else
        echo -e "\n${AMARELO}${NEGRITO}[2/4] Compilando código C...${NC}"
        gcc -Wall -Wextra -O2 *.c -o "$EXECUTAVEL" -lm 2> "$LOG_COMPILACAO"
        if [ $? -eq 0 ]; then
            STATUS_COMP="SUCESSO"
            COMPILOU=1
            rm -f "$LOG_COMPILACAO"
            echo -e "${VERDE}✔ Compilação concluída sem erros!${NC}"
        else
            STATUS_COMP="ERRO DE COMPILAÇÃO"
            COMPILOU=0
            echo -e "${VERMELHO}✖ Erro de compilação! Detalhes salvos em '$LOG_COMPILACAO'.${NC}"
        fi
    fi
fi

# 3. Execução dos Casos de Teste (Detecção automática de formato)
TOTAL_TESTES=0
ACERTOS=0
ERROS=0

if [ "$COMPILOU" -eq 1 ]; then
    echo -e "\n${AMARELO}${NEGRITO}[3/4] Executando casos de teste...${NC}"

    # Coleta arquivos de entrada suportando 'caso*' ou '*.in'
    LISTA_ENTRADAS=()
    if ls "$PASTA_ENTRADAS"/caso* 1> /dev/null 2>&1; then
        mapfile -t LISTA_ENTRADAS < <(ls "$PASTA_ENTRADAS"/caso* | sort -V)
    elif ls "$PASTA_ENTRADAS"/*.in 1> /dev/null 2>&1; then
        mapfile -t LISTA_ENTRADAS < <(ls "$PASTA_ENTRADAS"/*.in | sort -V)
    fi

    for arquivo_in in "${LISTA_ENTRADAS[@]}"; do
        [ -f "$arquivo_in" ] || continue

        nome_teste=$(basename "$arquivo_in")

        # Descobre automaticamente onde está o gabarito correspondente
        if [[ "$nome_teste" == caso* ]]; then
            numero_caso=${nome_teste#caso}
            arquivo_out="$PASTA_GABARITOS/out$numero_caso"
        else
            base_nome="${nome_teste%.in}"
            if [ -f "$PASTA_GABARITOS/$base_nome.out" ]; then
                arquivo_out="$PASTA_GABARITOS/$base_nome.out"
            else
                arquivo_out="$PASTA_ENTRADAS/$base_nome.out"
            fi
        fi

        TOTAL_TESTES=$((TOTAL_TESTES + 1))

        INICIO_MS=$(date +%s%3N)
        timeout "${TIMEOUT_SEGUNDOS}s" "$EXECUTAVEL" < "$arquivo_in" > "$SAIDA_TEMP" 2>/dev/null
        STATUS_EXEC=$?
        FIM_MS=$(date +%s%3N)
        TEMPO_SEG=$(awk "BEGIN {printf \"%.3fs\", ($FIM_MS - $INICIO_MS)/1000}")

        if [ $STATUS_EXEC -eq 124 ]; then
            echo -e "  • Teste ${NEGRITO}$nome_teste${NC}: ${VERMELHO}⏱ TEMPO EXCEDIDO (>${TIMEOUT_SEGUNDOS}s)${NC}"
            ERROS=$((ERROS + 1))
        elif [ $STATUS_EXEC -ne 0 ]; then
            echo -e "  • Teste ${NEGRITO}$nome_teste${NC}: ${VERMELHO}💥 ERRO DE EXECUÇÃO (Exit Code: $STATUS_EXEC)${NC} ${CINZA}[$TEMPO_SEG]${NC}"
            ERROS=$((ERROS + 1))
        elif [ -f "$arquivo_out" ] && diff -w -B -q "$arquivo_out" "$SAIDA_TEMP" > /dev/null; then
            echo -e "  • Teste ${NEGRITO}$nome_teste${NC}: ${VERDE}✔ CORRETO${NC} ${CINZA}[$TEMPO_SEG]${NC}"
            ACERTOS=$((ACERTOS + 1))
        else
            echo -e "  • Teste ${NEGRITO}$nome_teste${NC}: ${VERMELHO}✖ INCORRETO${NC} ${CINZA}[$TEMPO_SEG]${NC}"
            ERROS=$((ERROS + 1))
            if [ -f "$arquivo_out" ]; then
                echo -e "    ${AMARELO}Esperado ($arquivo_out):${NC} $(cat "$arquivo_out")"
                echo -e "    ${CIANO}Obtido (seu código)   :${NC} $(cat "$SAIDA_TEMP")"
            else
                echo -e "    ${VERMELHO}Gabarito '$arquivo_out' não encontrado!${NC}"
            fi
        fi
    done
fi

# 4. Cálculo da Nota Final
if [ "$COMPILOU" -eq 1 ] && [ "$TOTAL_TESTES" -gt 0 ]; then
    NOTA=$(awk "BEGIN {printf \"%.2f\", ($ACERTOS / $TOTAL_TESTES) * 10}")
else
    NOTA="0.00"
fi

if awk "BEGIN {exit !($NOTA >= 7.0)}"; then
    SITUACAO="APROVADO / EXCELENTE"
    COR_SITUACAO=$VERDE
elif awk "BEGIN {exit !($NOTA >= 5.0)}"; then
    SITUACAO="SATISFATÓRIO (REVISAR FALHAS)"
    COR_SITUACAO=$AMARELO
else
    SITUACAO="INSUFICIENTE"
    COR_SITUACAO=$VERMELHO
fi

# 5. Relatório Visual
echo -e "\n${AMARELO}${NEGRITO}[4/4] Gerando relatório final...${NC}\n"
echo -e "${CIANO}========================================================================${NC}"
echo -e "${NEGRITO}             RELATORIO DE CORRECAO                                     ${NC}"
echo -e "${CIANO}========================================================================${NC}"
echo -e " ${NEGRITO}Exercício${NC}            : ${CIANO}$EXERCICIO${NC}"
echo -e " ${NEGRITO}Aluno${NC}                : ${CIANO}$ALUNO${NC}"
echo -e " ${NEGRITO}Data e Hora${NC}          : $DATA_ATUAL"
echo -e "------------------------------------------------------------------------"
echo -e " ${NEGRITO}Arquivos (.c)${NC}        : $QTD_C encontrado(s) [ $ARQUIVOS_C]"
echo -e " ${NEGRITO}Status Compilação${NC}    : $STATUS_COMP"
echo -e "------------------------------------------------------------------------"
echo -e " ${NEGRITO}Total de Testes${NC}      : $TOTAL_TESTES"
echo -e " ${NEGRITO}Saídas Corretas${NC}      : ${VERDE}$ACERTOS${NC}"
echo -e " ${NEGRITO}Saídas Incorretas${NC}    : ${VERMELHO}$ERROS${NC}"
echo -e "------------------------------------------------------------------------"
echo -e " ${NEGRITO}NOTA FINAL${NC}           : ${AMARELO}${NEGRITO}$NOTA / 10.00${NC}"
echo -e " ${NEGRITO}SITUAÇÃO${NC}             : ${COR_SITUACAO}${NEGRITO}$SITUACAO${NC}"
echo -e "${CIANO}========================================================================${NC}"

# 6. Atualização do Boletim (.txt e .csv) sem duplicatas
if [ ! -f "$ARQUIVO_NOTAS_GERAL" ]; then
    printf "%-22s | %-18s | %-19s | %-7s | %-10s\n" "ALUNO" "EXERCICIO" "DATA/HORA" "ACERTOS" "NOTA FINAL" > "$ARQUIVO_NOTAS_GERAL"
    echo "----------------------------------------------------------------------------------------" >> "$ARQUIVO_NOTAS_GERAL"
else
    grep -v "^${ALUNO}[[:space:]]*|[[:space:]]*${EXERCICIO}[[:space:]]*|" "$ARQUIVO_NOTAS_GERAL" > "${ARQUIVO_NOTAS_GERAL}.tmp" && mv "${ARQUIVO_NOTAS_GERAL}.tmp" "$ARQUIVO_NOTAS_GERAL"
fi
printf "%-22s | %-18s | %-19s | %2d/%-4d | %6s/10\n" "$ALUNO" "$EXERCICIO" "$DATA_ATUAL" "$ACERTOS" "$TOTAL_TESTES" "$NOTA" >> "$ARQUIVO_NOTAS_GERAL"

if [ ! -f "$ARQUIVO_CSV" ]; then
    echo "Aluno;Exercicio;Data_Hora;Arquivos_C;Compilacao;Acertos;Total_Testes;Nota" > "$ARQUIVO_CSV"
else
    grep -v "^${ALUNO};${EXERCICIO};" "$ARQUIVO_CSV" > "${ARQUIVO_CSV}.tmp" && mv "${ARQUIVO_CSV}.tmp" "$ARQUIVO_CSV"
fi
echo "$ALUNO;$EXERCICIO;$DATA_ATUAL;$QTD_C;$STATUS_COMP;$ACERTOS;$TOTAL_TESTES;$NOTA" >> "$ARQUIVO_CSV"

echo -e "\n${VERDE}✔ Boletim atualizado em:${NC} $ARQUIVO_NOTAS_GERAL e $ARQUIVO_CSV\n"

