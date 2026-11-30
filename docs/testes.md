# Testes do CleanMIPS

## Ambiente e evidências

Este documento consolida os testes de integração e regressão executados em 30/11/2026, durante o Incremento 07. O código consolidado corresponde ao commit `e4f5362`; neste Incremento 08 foram revistas a documentação e as evidências existentes, sem alterar os arquivos Assembly.

As execuções ocorreram no MARS 4.5 por terminal no Linux. O ambiente de revisão é Ubuntu 24.04, com OpenJDK 21.0.13.1. Foram utilizadas pseudoinstruções, delayed branching desabilitado e montagem conjunta de `robo.asm` e `mapa.asm`. A instalação em uma máquina nova e a interface gráfica não foram testadas.

Para reproduzir no Linux, após a preparação descrita no [README](../README.md), execute da raiz do repositório:

```bash
java -jar "$HOME/Tools/MARS/Mars4_5.jar" nc me ae1 se2 sm p src/robo.asm
```

Cada cenário começa em uma nova execução, com posição (0,0), bateria 30, limpas 0, sujeiras restantes 8 e o mapa original. Cada comando deve ser enviado em uma linha, seguido de Enter. A notação `(D A) × 15` significa repetir o par quinze vezes; não deve ser digitada literalmente.

Os oito cenários principais e treze adicionais foram executados antes e depois do ajuste da pilha. A aprovação considerou saída observada, estado final, quantidade de menus, mensagens e código de saída zero. Um script enviou comandos ao MARS e comparou cada mapa impresso e os relatórios com os resultados esperados. Dumps binários confirmaram bateria, contadores, dimensões, coordenadas e os 36 bytes da matriz. O modelo lógico usado na comparação foi uma verificação adicional, não substituiu o simulador.

## Cenários principais

A **rota V** contém os 24 movimentos abaixo:

```text
S S S S S W W D D S S D D D W W W W A A W A A A
```

| ID e objetivo | Entradas | Resultado esperado | Resultado observado | Situação |
| :--- | :--- | :--- | :--- | :--- |
| T01 — Execução normal e vitória | Rota V | 24 movimentos, (0,0), bateria 6/30, limpas 8/8, restantes 0; vitória automática | Valores exatos, progresso 100% e vitória; comandos extras `E R Q` não foram consumidos | Aprovado |
| T02 — Derrota por energia | `D D`, depois `(A D) × 14` | 30 movimentos, (0,2), bateria 0/30, limpas 1/8, restantes 7; derrota automática | Valores exatos e derrota; comandos extras `E Q` não foram consumidos | Aprovado |
| T03 — Limpeza completa fora da base | Primeiros 23 movimentos da rota V, `E`, depois `A` | Continuar em (0,1), com bateria 7/30 e limpeza completa; vencer após o último `A` | Consulta mostrou (0,1), 7/30 e 100%; último movimento venceu na base com 6/30 | Aprovado |
| T04 — Limite de energia na estação | `(D A) × 15`, depois `E W S A D R E Q` | Zero na base sem derrota; movimentos bloqueados; recarga para 30 | Consulta com 0/30, quatro bloqueios por energia, recarga para 30 e saída voluntária | Aprovado |
| T05 — Movimento contra parede | `S D E Q` | Bloqueio em (1,1); permanecer em (1,0), bateria 29/30, limpas 0/8 e restantes 8 | Um bloqueio, valores exatos e matriz preservada | Aprovado |
| T06 — Recarga fora da base | `D R E Q` | Recarga rejeitada; (0,1), bateria 29/30 | Uma rejeição, valores exatos e matriz preservada | Aprovado |
| T07 — Entrada inválida e recuperação | Entradas descritas abaixo; depois `e d e q` | Dez erros sem alterar o estado; consulta e movimento seguintes funcionam | Dez erros, consulta inicial intacta; depois (0,1), bateria 29/30, limpas 0/8 e restantes 8 | Aprovado |
| T08 — Saída voluntária | `D Q` | Mensagem de saída e relatório em (0,1), bateria 29/30 | Valores exatos, sem vitória/derrota nem novo menu | Aprovado |

As dez entradas de T07, uma por linha, foram: `9`, `WW`, `W ` com espaço final, linha vazia, 200 letras `W`, 63 letras `W` seguidas de `D` (64 caracteres), 4.096 letras `D`, ` E` com espaço inicial, `R R` e uma tabulação. O trecho excedente das linhas longas não se tornou um comando posterior. Os testes não justificaram alterar a rotina de leitura existente.

Em T01 e T02, não houve retorno ao menu após o encerramento. Os relatórios finais também corresponderam aos valores lidos nos dumps. A célula da base permaneceu `B` em todos os casos; o `R` existiu apenas na exibição.

## Regressões adicionais

| ID e objetivo | Entradas | Resultado esperado e observado | Situação |
| :--- | :--- | :--- | :--- |
| A01 — Saída inicial | `Q` | Estado inicial intacto no relatório e no dump | Aprovado |
| A02 — Consulta somente de leitura | `E e Q` | Duas consultas e relatório final idênticos; memória igual à execução A01 | Aprovado |
| A03 — Limpeza sem duplicação | `d d a d e q` | (0,2), bateria 26/30, limpas 1/8, restantes 7, progresso 12%; célula (0,2) armazenada como `.` | Aprovado |
| A04 — Capacidade máxima | `R r R E Q` | Três recargas mantêm a bateria em 30; mapa, posição e contadores intactos | Aprovado |
| A05 — Retorno e recarga | `D D A A E r E q` | Na base, bateria passa de 26 para 30; limpas 1/8 e restantes 7 preservados | Aprovado |
| A06 — Recarga rejeitada pela linha | `S r e q` | Rejeição em (1,0), bateria 29/30 e nenhuma limpeza | Aprovado |
| A07 — Vitória com bateria zero | `(D A) × 3`, depois rota V | Vitória em (0,0), bateria 0/30 e limpas 8/8 | Aprovado |
| A08 — Mapa limpo sem energia fora da base | Primeiros 22 movimentos da rota V, depois `(A D) × 4` | Derrota em (0,2), bateria 0/30 e limpas 8/8 | Aprovado |
| A09 — Minúsculas | Rota V em minúsculas | Vitória em (0,0), bateria 6/30 e limpas 8/8 | Aprovado |
| B1 — Borda superior | `W E Q` | Bloqueio, posição (0,0) e bateria 30/30 | Aprovado |
| B2 — Borda esquerda | `A E Q` | Bloqueio, posição (0,0) e bateria 30/30 | Aprovado |
| B3 — Borda inferior | `S S S S S S E Q` | Cinco movimentos e um bloqueio; (5,0), bateria 25/30 e limpas 2/8 | Aprovado |
| B4 — Borda direita | `D D D S D D W D E Q` | Sete movimentos e um bloqueio; (0,5), bateria 23/30 e limpas 2/8 | Aprovado |

## Registradores e verificações estáticas

Uma cópia instrumentada de `tentar_mover` foi executada no MARS com um chamador alinhado e valores sentinela em `$s0/$s1`. Os sete caminhos cobriram direita válida, esquerda válida, borda superior, baixo válido, parede à direita, direção inválida e bateria zero.

Os retornos observados foram `1, 1, 0, 1, 0, 0, -1`. Os registradores preservados, o endereço de retorno e `$sp` foram restaurados. Antes do ajuste, o quadro de 12 bytes deixava `$sp % 8 = 4`; após o ajuste para 16 bytes, o resto foi zero nos sete caminhos. No programa real, `Q` e `D Q` terminaram com `$sp = 0x7fffeff8`.

A contagem de 271 linhas de instruções é uma análise estática do fonte, detalhada na [ficha técnica](ficha-tecnica.md). A busca exaustiva por posição e conjunto de sujeiras visitadas confirmou o mínimo de 24 movimentos para limpar e voltar à base. Essas duas verificações são distintas dos testes executados no MARS.

Na consolidação documental, as opções `p`, `sm`, `nc`, `me`, `ae1` e `se2` foram conferidas no help do JAR e no [manual oficial](https://dpetersanderson.github.io/Help/MarsHelpCommand.html). Os nomes das opções da interface foram conferidos na documentação e no código do MARS. Isso não equivale a uma execução da interface gráfica.

## Histórico e pendências

As validações anteriores de menu, matriz, consulta, energia e encerramento foram reunidas nos cenários atuais para evitar repetir resultados de versões provisórias. No Incremento 04 também foram verificados total zero de sujeiras e limpeza completa em cópias de teste com contadores ajustados; esses casos não integram as 21 execuções com o mapa original descritas acima.

As observações foram registradas a partir das execuções e dos logs/dumps produzidos na revisão. Os artefatos de diagnóstico não estão versionados; as sequências deste documento permitem reproduzir os cenários principais sem depender do ambiente de testes original.

| Verificação | Situação |
| :--- | :--- |
| Núcleo da simulação por terminal no Linux | 21 cenários aprovados; nenhuma falha de alta gravidade reproduzida |
| Instalação das dependências e download em uma máquina Linux nova | Pendente de execução integral; comandos conferidos com as fontes oficiais |
| Montagem e execução pela interface gráfica do MARS | Pendente |
| Instalação e execução no Windows/PowerShell | Pendente; instruções revisadas, sem execução nessa plataforma |
| Acompanhamento manual passo a passo | Pendente; as verificações de registradores utilizaram instrumentação automatizada |
