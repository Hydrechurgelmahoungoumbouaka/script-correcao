/*
 * EXERCÍCIO: Distância entre Dois Pontos de um Triângulo Retângulo
 * AUTOR: Hydrech Mahoungou
 *
 * OBJETIVO:
 * Praticar a manipulação de coordenadas (2D) e o cálculo da distância euclidiana
 * entre dois pontos. O exercício já fornece as assinaturas das funções a serem
 * implementadas e utilizadas.
 *
 * INSTRUÇÕES DE TESTE:
 * Crie arquivos de entrada (in) e saída (out) para testar o seu programa,
 * além de utilizar os casos de teste disponibilizados pelo professor.
 *
 * ATENÇÃO:
 * É estritamente proibido alterar as interfaces/funções fornecidas pelo professor.
 * Caso haja qualquer modificação nelas, o aluno receberá nota zero.
 */

#include <stdio.h>
#include <math.h>

/*
 * Estrutura que representa um ponto no plano cartesiano bidimensional (2D).
 */
typedef struct Ponto
{
    float x; // Coordenada no eixo horizontal (abscissa)
    float y; // Coordenada no eixo vertical (ordenada)
} tPonto;

/*
 * Cria e inicializa um ponto a partir das coordenadas x e y fornecidas.
 * @param x: Valor da coordenada X.
 * @param y: Valor da coordenada Y.
 * @return Uma estrutura tPonto inicializada com (x, y).
 */
tPonto constructPonto(float x, float y)
{
    tPonto p;
    p.x = x;
    p.y = y;
    return p;
}

/*
 * Lê as coordenadas (x e y) de um ponto a partir da entrada padrão.
 * @return Uma estrutura tPonto com os valores lidos.
 */
tPonto lePonto()
{
    float x;
    float y;
    scanf("%f %f", &x, &y);
    return constructPonto(x, y);
}

/*
 * Atualiza o valor da coordenada X de um ponto existente.
 * @param P: Ponto original.
 * @param x: Novo valor para a coordenada X.
 * @return O ponto atualizado com a nova coordenada X.
 */
tPonto atribuiPontX(tPonto P, float x)
{
    P.x = x;
    return P;
}

/*
 * Atualiza o valor da coordenada Y de um ponto existente.
 * @param P: Ponto original.
 * @param y: Novo valor para a coordenada Y.
 * @return O ponto atualizado com a nova coordenada Y.
 */
tPonto atribuiPontY(tPonto P, float y)
{
    P.y = y;
    return P;
}

/*
 * Obtém o valor da coordenada X de um ponto.
 * @param p: Ponto do qual se deseja extrair a coordenada.
 * @return O valor float da coordenada X.
 */
float obtenhaPontoX(tPonto p)
{
    return (p.x);
}

/*
 * Obtém o valor da coordenada Y de um ponto.
 * @param p: Ponto do qual se deseja extrair a coordenada.
 * @return O valor float da coordenada Y.
 */
float obtenhaPontoY(tPonto p)
{
    return (p.y);
}

/*
 * Calcula a distância euclidiana entre dois pontos no plano 2D.
 * @param p1: Primeiro ponto.
 * @param p2: Segundo ponto.
 * @return A distância euclidiana entre p1 e p2.
 */
float calculaDistanciaEuclidiana(tPonto p1, tPonto p2)
{
    float dist = sqrt(pow(p2.x - p1.x, 2) + pow(p2.y - p1.y, 2));
    return dist;
}

/*
 * Função principal: ponto de entrada para leitura dos pontos, cálculo da distância
 * e exibição dos resultados. Dica: use %g na função printf da main.
 */
int main()
{
    float x1, y1, x2, y2;
    scanf("%f%f%f%f", &x1, &y1, &x2, &y2);
    tPonto p1 = constructPonto(x1, y1);
    tPonto p2 = constructPonto(x2, y2);
    float d = calculaDistanciaEuclidiana(p1, p2);
    printf("%g\n", d);
    return 0;
}
