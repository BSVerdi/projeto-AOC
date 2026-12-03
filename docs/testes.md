# Testes do CleanMIPS

## Ambiente e método

Os testes registrados foram executados em 30/11/2026 no MARS 4.5, em Ubuntu 24.04 com OpenJDK 21.0.13.1. O programa foi montado com os dois arquivos Assembly, pseudoinstruções habilitadas e delayed branching desabilitado. Além das verificações descritas neste documento, a dupla utilizou o simulador diretamente durante o desenvolvimento e os testes.

Os cenários funcionais e gráficos foram executados de forma automatizada no MARS, comparando a saída do console e os dados da simulação com os resultados esperados. No Bitmap Display, também foram conferidos o mapa, as cores, os textos e as capturas da execução. A configuração inicial era de 256×256 pixels; a partir da GUI-02, passou a 512×256, com unidades de 8×8 pixels e base em `0x10008000`. As verificações específicas de memória, registradores e pilha aparecem nas seções correspondentes.

Cada cenário começa em uma execução nova, com posição (0,0), bateria 30, limpas 0, oito sujeiras restantes e o mapa original. Envie um comando por linha. A notação `(D A) × 15` significa repetir o par quinze vezes e não deve ser digitada literalmente. A preparação da IDE e da ferramenta gráfica está no [README](../README.md). Para executar somente pelo console, use, na raiz do projeto:

```bash
java -jar "$HOME/Tools/MARS/Mars4_5.jar" nc me ae1 se2 sm p src/robo.asm
```

Os 21 cenários funcionais foram repetidos após a integração da interface gráfica. A regressão final também incluiu 26 execuções gráficas e dois ensaios específicos da fonte e da exibição de números. Os resultados detalhados estão disponíveis no [registro da regressão final](evidencias/gui-04/resultados-regressao.json).

## Cenários principais

A **rota V** contém os 24 movimentos:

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

As dez entradas de T07, uma por linha, foram: `9`, `WW`, `W ` com espaço final, linha vazia, 200 letras `W`, 63 letras `W` seguidas de `D` (64 caracteres), 4.096 letras `D`, ` E` com espaço inicial, `R R` e uma tabulação. O trecho excedente das linhas longas não se tornou um comando posterior.

Em T01 e T02, não houve retorno ao menu após o encerramento. Os relatórios corresponderam aos valores lidos na memória. A base permaneceu armazenada como `B` em todos os casos; `R` existiu apenas na exibição.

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

## Verificações técnicas

Uma cópia instrumentada de `tentar_mover` exercitou direita válida, esquerda válida, borda superior, baixo válido, parede à direita, direção inválida e bateria zero. Os retornos foram `1, 1, 0, 1, 0, 0, -1`, com registradores e retorno preservados. A correção do quadro de 12 para 16 bytes manteve `$sp` alinhado a oito bytes nos sete caminhos. No programa completo, `Q` e `D Q` terminaram com `$sp = 0x7fffeff8`.

Os ensaios gráficos verificaram `$s0`–`$s7`, `$v0`, `$sp`, retorno e alinhamento nas chamadas aninhadas, além dos limites de cada retângulo. Os dados da matriz, bateria e contadores foram preservados pela renderização. Na configuração atual, o framebuffer ocupa `0x10008000`–`0x10009fff`; a última palavra é `0x10009ffc`, correspondente a (63,31). As palavras imediatamente anterior e posterior permaneceram intactas. Na GUI-01, a área era menor e terminava em `0x10008fff`, com última unidade em (31,31).

Os testes H08, F10 e U09 acompanharam a ampliação das rotinas gráficas. Foram exercitados os códigos de evento 0–4, 99 e -1; códigos desconhecidos produziram o estado neutro. O HUD chamado isoladamente preservou `RECARGA`. A fonte foi conferida com os 26 símbolos, string vazia e símbolos ausentes; os números incluíram 0–30 e 99. Os desenhos e o acesso ao canto da tela respeitaram os limites. Os dois ensaios de fonte e números passaram novamente na GUI-04.

Cópias de teste com contadores ajustados verificaram o caso de total zero de sujeiras, tanto na consulta do Incremento 04 quanto no HUD de H08, sem divisão por zero. Esses casos são separados das 21 execuções com o mapa original e não alteraram os dados do repositório.

A análise estática confirmou 13 procedimentos e 595 linhas de instruções, conforme a [ficha técnica](ficha-tecnica.md). Uma busca exaustiva confirmou o mínimo de 24 movimentos para limpar o mapa e voltar à base. A contagem e a busca são verificações distintas das execuções no MARS.

## GUI-01 — Validação do Bitmap Display

Foram aprovadas 11 execuções gráficas: G02 reúne três; cada outra linha, uma. G05 agrupa os casos de recarga e G06, os encerramentos. A configuração histórica de 256×256 não deve ser usada para executar o HUD atual.

| Cenário | Entradas | Resultado esperado | Resultado observado | Situação |
| :--- | :--- | :--- | :--- | :--- |
| G01 — Inicialização | `Q` | Grade 6×6, quatro tipos de célula e robô sobre a base | Robô vermelho sobre base verde em (0,0), bateria 30, limpas 0 e restantes 8; [captura](evidencias/gui-01/inicial.png) | Aprovado |
| G02 — Movimento | Execuções separadas com `D Q`, `D D Q` e `D D S Q` | Robô acompanha (0,1), (0,2) e (1,2), sem rastros | Imagens e memória corretas nas três execuções; baterias 29, 28 e 27, respectivamente; [captura após D D S](evidencias/gui-01/movimento.png) | Aprovado |
| G03 — Limpeza | `D D A Q` | Célula (0,2) fica livre ao sair; apenas um robô em (0,1) | Fundo cinza claro em (0,2), bateria 27, limpas 1, restantes 7; [captura](evidencias/gui-01/limpeza.png) | Aprovado |
| G04 — Obstáculos | `W A S D E Q` | Bloquear bordas superior/esquerda e parede em (1,1); somente `S` move | Robô em (1,0), bateria 29, limpas 0, restantes 8 e imagem correspondente | Aprovado |
| G05 — Retorno e recarga | `D D A A R E Q` | Base preservada, energia restaurada e limpeza mantida | Robô na base, bateria 30, limpas 1, restantes 7 | Aprovado |
| G05 — Recarga fora da base | `D R E Q` | Rejeição sem mudar desenho ou estado | Robô em (0,1), bateria 29, limpas 0 e restantes 8 | Aprovado |
| G05 — Zero na base | `(D A) × 15`, depois `E R E Q` | Continuar na base e permitir recarga | Robô sobre a base, bateria final 30, sem limpeza adicional | Aprovado |
| G06 — Vitória | Rota V | Mapa limpo, robô sobre a base e fim automático | Imagem final correta, bateria 6, limpas 8, restantes 0; [captura](evidencias/gui-01/vitoria.png) | Aprovado |
| G06 — Derrota | `D D`, depois `(A D) × 14` | Fim automático com robô fora da base | Imagem final em (0,2), bateria 0, limpas 1, restantes 7; [captura](evidencias/gui-01/derrota.png) | Aprovado |

**G07 — Regressão:** os 21 cenários funcionais passaram novamente com as chamadas gráficas ativas e a ferramenta fechada. As comparações de imagem, memória e limites também passaram nas 11 execuções; as cinco [capturas da GUI-01](evidencias/gui-01/) foram inspecionadas.

## GUI-02 — Painel de bateria e progresso

A ampliação para 512×256 acomodou as barras sem alterar o mapa ou as regras. Na tabela, as larguras preenchidas correspondem primeiro à bateria, de 30 unidades, e depois à limpeza, de 24.

| Teste | Entradas ou método | Resultado esperado | Resultado observado | Situação |
| :--- | :--- | :--- | :--- | :--- |
| H01 — Inicialização | `Q` | Mapa à esquerda, bateria cheia e progresso vazio | (0,0), bateria 30/30, limpas 0/8; barras 30 e 0; [captura](evidencias/gui-02/inicial.png) | Aprovado |
| H02 — Consumo e consulta | `D D E Q` | Bateria 28, uma limpeza, posição (0,2) e consulta coerente | Valores exatos, restantes 7; barras 28 e 3; [captura](evidencias/gui-02/consumo.png) | Aprovado |
| H03 — Limpeza sem duplicação | `D D A D E Q` | Revisitar (0,2) consome energia sem limpar novamente | Bateria 26, limpas 1, restantes 7; barras 26 e 3; [captura](evidencias/gui-02/revisita.png) | Aprovado |
| H04 — Recarga na base | `D D A A R E Q` | Restaurar a barra superior, mantendo o progresso | (0,0), bateria 30, limpas 1, restantes 7; barras 30 e 3; [captura](evidencias/gui-02/recarga.png) | Aprovado |
| H05 — Zero na base | `(D A) × 15`, depois `E Q` | Barra vazia sem derrota, consulta e saída disponíveis | (0,0), bateria 0, limpas 0, restantes 8; barras 0 e 0; saída voluntária; [captura](evidencias/gui-02/zero-base.png) | Aprovado |
| H06 — Vitória | Rota V | Progresso completo e estado final visível | (0,0), bateria 6, limpas 8, restantes 0; barras 6 e 24; vitória automática; [captura](evidencias/gui-02/vitoria.png) | Aprovado |
| H07 — Derrota | `D D`, depois `(A D) × 14` | Bateria vazia e estado final fora da base | (0,2), bateria 0, limpas 1, restantes 7; barras 0 e 3; derrota automática; [captura](evidencias/gui-02/derrota.png) | Aprovado |
| H08 — Memória e convenções | Comparação de framebuffer, sentinelas e chamador instrumentado | Limites, estado, registradores e pilha preservados | Controles de memória, registradores, pilha e retorno aprovados | Aprovado |
| H09 — Comandos sem efeito gráfico | Execuções separadas com `W A S D E Q` e com `9`, `WW`, linha vazia, `E e Q` | Somente o movimento válido `S` altera posição e bateria; erros e consultas preservam indicadores | Primeiro caso: (1,0), bateria 29, barras 29 e 0; segundo: estado inicial e barras 30 e 0 | Aprovado |

Foram aprovadas 16 execuções gráficas. Além das nove de H01–H07 e H09, passaram: `D Q`, `D D Q`, `D D S Q`, `D D A Q`, `D R E Q`, `(D A) × 15` seguido de `E R E Q` e `(D A) × 3` seguido da rota V. Foram confirmados os estados intermediários, a rejeição de recarga fora da base, a recuperação de zero para 30 e a vitória com zero, cujas barras ficaram em 0 e 24. Os 21 casos funcionais e as verificações de H08 também passaram. As sete [capturas da GUI-02](evidencias/gui-02/) mostram a interface anterior aos textos e alertas.

## GUI-03 — Feedback visual dos eventos

Os avisos desta etapa eram faixas coloridas. F01–F09 reúnem 18 execuções com a ferramenta conectada. `Q`, nos casos sem encerramento automático, preservou o último desenho.

| Teste | Entradas ou método | Resultado esperado | Resultado observado | Situação |
| :--- | :--- | :--- | :--- | :--- |
| F01 — Inicialização | `Q` | Bateria verde cheia, progresso vazio, evento neutro | (0,0), bateria 30, limpas 0, restantes 8; faixa preta; [captura](evidencias/gui-03/inicial.png) | Aprovado |
| F02 — Bateria baixa | `(D A) × 12`, depois `D E Q` | 25 movimentos, (0,1), bateria 5 e barra âmbar | Valores exatos, nenhuma limpeza, faixa neutra; [captura](evidencias/gui-03/bateria-baixa.png). Execuções separadas confirmaram verde com 6 e âmbar com 1 | Aprovado |
| F03 — Movimento bloqueado | `S D E Q`; separadamente `W E Q` | Parede e borda geram aviso laranja sem consumo adicional | Parede: (1,0), bateria 29; borda: (0,0), bateria 30; contadores intactos e faixa laranja; [captura da parede](evidencias/gui-03/bloqueio.png) | Aprovado |
| F04 — Limpeza e persistência | `S D W E Q`; separadamente `S D`, depois `9`, `WW`, linha vazia, `E Q` | Movimento válido limpa o aviso; erros e consulta o preservam | Primeiro: (0,0), bateria 28, faixa preta; [captura](evidencias/gui-03/aviso-limpo.png). Segundo: (1,0), bateria 29, faixa laranja | Aprovado |
| F05 — Recarga aceita | `D A R E Q`; separadamente `D A R D E Q` | Recuperar energia e indicar recarga; movimento seguinte limpa o aviso | Primeiro: bateria 30 na base e faixa verde-água; [captura](evidencias/gui-03/recarga.png). Segundo: (0,1), bateria 29, faixa preta; nenhuma limpeza nos dois casos | Aprovado |
| F06 — Recarga rejeitada | `D R E Q`; separadamente `S D R E Q` | Manter energia e não mostrar sucesso | Primeiro: (0,1), bateria 29, faixa preta. Segundo: (1,0), bateria 29, aviso laranja anterior preservado | Aprovado |
| F07 — Vitória | Rota V; separadamente `(D A) × 3` seguido da rota V | Base, limpeza completa e aviso verde final | Bateria 6, limpas 8, restantes 0 e faixa verde; [captura](evidencias/gui-03/vitoria.png). A outra execução venceu com bateria 0 e faixa verde | Aprovado |
| F08 — Derrota | `D D`, depois `(A D) × 14` | Energia zero fora da base e aviso vermelho final | (0,2), bateria 0, limpas 1, restantes 7 e faixa vermelha; encerramento automático; [captura](evidencias/gui-03/derrota.png) | Aprovado |
| F09 — Zero na base e recuperação | Três execuções: `(D A) × 15`, depois `E Q`, `W S A D E Q` ou `R E Q` | Barra vazia sem derrota, sem falso bloqueio por parede; recarga recupera a barra | Nos dois primeiros: bateria 0, faixa preta e saída voluntária; quatro rejeições por energia na segunda execução. No terceiro: bateria 30 verde, faixa verde-água; nenhuma limpeza | Aprovado |
| F10 — Integridade | Comparações do framebuffer e chamador instrumentado | Estado, matriz, limites, áreas, registradores e retorno preservados | Controles técnicos descritos acima aprovados | Aprovado |
| F11 — Regressão | 21 cenários do núcleo, com a ferramenta fechada | Mesmos consumos, mensagens, dados e encerramentos | Todos passaram, incluindo consultas, entradas longas e movimentos bloqueados | Aprovado |

Passaram as 18 execuções, a regressão dos 21 casos funcionais e os ensaios de F10. O aviso ocupava (33,14), com 30×4 unidades; a limpeza ficava em y=20–23. Essas posições são históricas e foram substituídas pelo layout da GUI-03.5. As sete [capturas da GUI-03](evidencias/gui-03/) registram as cores e a persistência esperadas.

## GUI-03.5 — Rótulos, números e mensagens no HUD

Esta etapa acrescentou `BAT`, `LIM`, valores e mensagens à interface. A inspeção técnica das capturas em 512×256, inclusive em cópias de análise em escala de cinza, confirmou a leitura dos cinco estados, sem cortes ou sobreposições. Isso não constitui um estudo de acessibilidade ou compreensão por usuários iniciantes.

| Teste | Entradas ou método | Resultado esperado | Resultado observado | Situação |
| :--- | :--- | :--- | :--- | :--- |
| U01 — Inicialização | `Q` | Mapa original, `BAT 30/30`, `PRONTO`, `LIM 0/8`, bateria cheia e progresso vazio | Textos, números, barras e posição (0,0) corretos; [captura](evidencias/gui-03.5/inicial.png) | Aprovado |
| U02 — Atualização | `D D E Q` | (0,2), `28/30`, `1/8`, barras proporcionais e `PRONTO` | Valores e desenho exatos; [captura](evidencias/gui-03.5/atualizacao.png) | Aprovado |
| U03 — Limites de bateria | Execuções separadas com `(D A) × 12`, acrescentando ou não `D`; `(D A) × 14` seguido de `D`; `(D A) × 15`; todos seguidos de `E Q` | 6 verde, 5 e 1 âmbar, 0 com barra vazia; valores numéricos corretos | Quatro estados corretos, sem limpeza ou alteração das regras; [captura com 5](evidencias/gui-03.5/bateria-baixa.png). Casos adicionais com 10 e 9 confirmaram a remoção da dezena anterior | Aprovado |
| U04 — Bloqueio | `S D E Q` | `TRAVADO`, (1,0), bateria 29, limpeza 0/8 | Texto preto sobre laranja; estado preservado após a parede; [captura](evidencias/gui-03.5/bloqueio.png) | Aprovado |
| U05 — Recarga | `D A R E Q` | `30/30`, `RECARGA`, barra cheia, limpeza 0/8 | Texto preto sobre verde-água e valores corretos; [captura](evidencias/gui-03.5/recarga.png) | Aprovado |
| U06 — Vitória | Rota V | Base, `6/30`, `8/8`, progresso completo e `VITORIA` | Valores exatos, texto preto sobre verde e encerramento automático; [captura](evidencias/gui-03.5/vitoria.png) | Aprovado |
| U07 — Derrota | `D D`, depois `(A D) × 14` | (0,2), `0/30`, `1/8`, barra vazia e `DERROTA` | Valores exatos, texto branco sobre vermelho e encerramento automático; [captura](evidencias/gui-03.5/derrota.png) | Aprovado |
| U08 — Legibilidade | Inspeção das cinco mensagens em capturas 512×256 e em cópias de análise em escala de cinza | Reconhecer os estados por palavras, com separação e contraste | `PRONTO`, `TRAVADO`, `RECARGA`, `VITORIA` e `DERROTA` permaneceram legíveis no tamanho nativo e em cinza | Aprovado por inspeção técnica |
| U09 — Memória e convenções | Dois executáveis instrumentados: fonte e números | Dados, retorno, registradores e pilha preservados; desenhos dentro dos limites | 26 símbolos, valores 0–30 e 99, chamadas aninhadas e limites aprovados | Aprovado |
| U10 — Regressão | 21 cenários do núcleo e cenários gráficos anteriores com os novos critérios | Mesmo comportamento; mapa preservado; aparência conforme o novo HUD | Console e estado idênticos a `f97ddd4` nos 21 cenários; 26 execuções gráficas aprovadas | Aprovado |

### Registro das 26 execuções gráficas

A tabela abaixo identifica cada execução também pelo nome usado no JSON da regressão. O estado esperado foi observado em todas: posição, bateria, limpeza e aviso final corresponderam à memória e à imagem. Os dados completos permanecem em [resultados-regressao.json](evidencias/gui-04/resultados-regressao.json). As sete [capturas da GUI-03.5](evidencias/gui-03.5/) documentam os casos principais.

| Execução | Entradas | Estado final esperado e observado: posição; bateria; limpeza | Aviso final | Situação |
| :--- | :--- | :--- | :--- | :--- |
| U01-inicial | `Q` | (0,0); 30/30; 0/8 | `PRONTO` | Aprovado |
| U02-atualizacao | `D D E Q` | (0,2); 28/30; 1/8 | `PRONTO` | Aprovado |
| U02-revisita | `d d a d e q` | (0,2); 26/30; 1/8 | `PRONTO` | Aprovado |
| U03-cinco | `(D A) × 12`, depois `D E Q` | (0,1); 5/30; 0/8 | `PRONTO` | Aprovado |
| U03-dez | `(D A) × 10`, depois `E Q` | (0,0); 10/30; 0/8 | `PRONTO` | Aprovado |
| U03-nove | `(D A) × 10`, depois `D E Q` | (0,1); 9/30; 0/8 | `PRONTO` | Aprovado |
| U03-seis | `(D A) × 12`, depois `E Q` | (0,0); 6/30; 0/8 | `PRONTO` | Aprovado |
| U03-um | `(D A) × 14`, depois `D E Q` | (0,1); 1/30; 0/8 | `PRONTO` | Aprovado |
| U03-zero | `(D A) × 15`, depois `E Q` | (0,0); 0/30; 0/8 | `PRONTO` | Aprovado |
| U04-borda | `W E Q` | (0,0); 30/30; 0/8 | `TRAVADO` | Aprovado |
| U04-limpar | `S D W E Q` | (0,0); 28/30; 0/8 | `PRONTO` | Aprovado |
| U04-parede | `S D E Q` | (1,0); 29/30; 0/8 | `TRAVADO` | Aprovado |
| U04-persistir | `S D`, `9`, `WW`, linha vazia, `E Q` | (1,0); 29/30; 0/8 | `TRAVADO` | Aprovado |
| U05-fora-base | `D R E Q` | (0,1); 29/30; 0/8 | `PRONTO` | Aprovado |
| U05-limpar-recarga | `D A R D E Q` | (0,1); 29/30; 0/8 | `PRONTO` | Aprovado |
| U05-persistir-bloqueio | `S D R E Q` | (1,0); 29/30; 0/8 | `TRAVADO` | Aprovado |
| U05-recarga | `D A R E Q` | (0,0); 30/30; 0/8 | `RECARGA` | Aprovado |
| U05-recarga-limpa | `D D A A R E Q` | (0,0); 30/30; 1/8 | `RECARGA` | Aprovado |
| U05-zero-recarga | `(D A) × 15`, depois `R E Q` | (0,0); 30/30; 0/8 | `RECARGA` | Aprovado |
| U06-vitoria | Rota V | (0,0); 6/30; 8/8 | `VITORIA` | Aprovado |
| U06-vitoria-zero | `(D A) × 3`, depois rota V | (0,0); 0/30; 8/8 | `VITORIA` | Aprovado |
| U07-derrota | `D D`, depois `(A D) × 14` | (0,2); 0/30; 1/8 | `DERROTA` | Aprovado |
| U07-derrota-limpa | Primeiros 22 movimentos da rota V, depois `(A D) × 4` | (0,2); 0/30; 8/8 | `DERROTA` | Aprovado |
| U10-celula-limpa | `D D A Q` | (0,1); 27/30; 1/8 | `PRONTO` | Aprovado |
| U10-movimento | `D D S Q` | (1,2); 27/30; 1/8 | `PRONTO` | Aprovado |
| U10-sem-energia | `(D A) × 15`, depois `W S A D E Q` | (0,0); 0/30; 0/8 | `PRONTO` | Aprovado |

As execuções confirmaram a troca de 10 para 9 sem resíduos, a limpeza sem duplicação e a preservação do aviso após consultas, erros e recarga rejeitada. Vitória com zero e derrota com o mapa limpo mantiveram os resultados corretos. Em U10, os 21 casos funcionais tiveram console e estado idênticos à referência `f97ddd4`.

## GUI-04 — Atualização durante a interação

No GUI-04, verificamos a atualização do Bitmap Display entre os comandos, com a ferramenta conectada antes da execução. As capturas mostram os avisos enquanto o programa aguarda a próxima entrada, e não somente após o encerramento. O [registro da IDE](evidencias/gui-04/resultados-ide.json) reúne os estados observados; esses ensaios automatizados são distintos do uso direto do simulador pela dupla.

| Caso | Sequência | Resultado esperado e observado | Situação |
| :--- | :--- | :--- | :--- |
| V01 — Inicialização | Go, sem comando prévio | Mapa 6×6, robô na base, `BAT 30/30`, `PRONTO`, `LIM 0/8`, bateria cheia e progresso vazio; [captura com console aguardando](evidencias/gui-04/inicial.png) | Aprovado |
| V02 — Atualização imediata | `D D E Q` | Primeiro movimento: (0,1), 29/30, 0/8; segundo: (0,2), 28/30, 1/8; `PRONTO` antes da entrada seguinte e consulta coerente | Aprovado |
| V03 — Bloqueio e persistência | `S D E W`, no cenário `S D E W R D Q` | `D` manteve (1,0), 29/30 e mostrou `TRAVADO`; aviso permaneceu durante a espera e a consulta `E`; `W` voltou à base, 28/30 e `PRONTO`; [captura durante a espera](evidencias/gui-04/bloqueio-aguardando.png) | Aprovado |
| V04 — Recarga e persistência | `D A R E D Q` | `R` restaurou 30/30 e mostrou `RECARGA`; aviso permaneceu durante a espera e consulta; `D` retornou a `PRONTO`, em (0,1), com 29/30; [captura](evidencias/gui-04/recarga-aguardando.png) | Aprovado |
| V05 — Energia | `(D A) × 15`, depois `E W R E Q` | 6 verde, 5 e 1 âmbar, zero na base sem derrota; `W` rejeitado por energia sem falso `TRAVADO`; `R` recuperou 30/30 e `RECARGA`; [captura com 5](evidencias/gui-04/bateria-baixa.png) | Aprovado |
| V06 — Vitória | Rota V | (0,0), 6/30, 8/8 e `VITORIA`; console apresentou relatório e encerramento automático; imagem permaneceu com o programa terminado; [captura](evidencias/gui-04/vitoria.png) | Aprovado |
| V07 — Derrota | `D D`, depois `(A D) × 14` | (0,2), 0/30, 1/8 e `DERROTA`; relatório, encerramento automático e desenho final preservado; [captura](evidencias/gui-04/derrota.png) | Aprovado |
| V08 — Saída voluntária | `Q` nos cenários sem fim automático | Relatório e saída voluntária, sem vitória ou derrota indevida; última imagem preservada | Aprovado |

O mapa, as mensagens e os indicadores corresponderam ao estado do programa. Os 21 casos funcionais, as 26 execuções gráficas e os dois ensaios de fonte e números continuaram aprovados. A inspeção das capturas confirmou a legibilidade dos textos e a atualização correta das células. Não foi necessário alterar o Assembly.

### Limitações encontradas na ferramenta

Abrir o Bitmap Display enquanto o programa aguardava entrada bloqueou a IDE. O diagnóstico identificou uma disputa interna do MARS entre a simulação e a interface, sem relação com o código MIPS. Enquanto o console ainda respondia, foi possível enviar `Q`, abrir e conectar a ferramenta, usar Run > Reset e executar novamente. Se a IDE já estiver bloqueada, a orientação é reabri-la e preparar o display antes do Go; a recuperação por menu nessa condição não foi verificada.

O Reset do Bitmap Display apagou apenas a imagem. A consulta `E` preservou os dados, mas não refez o desenho; um movimento válido o restaurou. Em velocidade reduzida, os laços demoraram a completar o aviso; voltar à velocidade máxima concluiu o desenho e liberou a próxima entrada. As medidas auxiliares de tempo estão no JSON da IDE e não representam um estudo de desempenho ou cintilação.

## Evidências e privacidade

As imagens em [evidencias](evidencias/) são capturas reais do Bitmap Display. Nas capturas completas da GUI-04, a parte superior foi recortada para evitar a exposição do caminho pessoal exibido na barra de título, sem modificar o console, os registradores ou a área gráfica. As imagens originais foram mantidas fora do repositório público.

As imagens iniciais de GUI-02 e GUI-03 são iguais, assim como as de inicialização e reinício de GUI-04. Elas foram mantidas porque documentam etapas ou cenários diferentes que chegam ao mesmo desenho. Não foi incluído dump bruto de threads. As cópias em escala de cinza foram usadas apenas para análise visual complementar.

## Demonstração e roteiro de apresentação

O CleanMIPS também foi executado diretamente pela dupla durante o desenvolvimento e os testes. Para apresentar suas principais funcionalidades, o roteiro abaixo reúne uma sequência curta de comandos que pode ser reproduzida no MARS.

Prepare o MARS e conecte o Bitmap Display conforme o README. Mantenha console e mapa visíveis e envie um comando por vez, observando o resultado antes de continuar:

```text
S
D
E
W
R
D
D
E
Q
```

O primeiro `D` deve mostrar `TRAVADO`, mantendo (1,0) e 29/30; `E` preserva o aviso. `W` retorna à base com 28/30 e `R` restaura 30/30, mostrando `RECARGA`. Os dois últimos movimentos chegam a (0,2), com 28/30, limpeza 1/8 e sete sujeiras restantes. A consulta confirma os valores e `Q` apresenta o relatório final.

Em execuções separadas, recomenda-se demonstrar também vitória (T01), derrota (T02), zero na base e recarga (T04), entrada inválida (T07) e reinício: após `Q`, usar Run > Reset e Go para restaurar o estado inicial.

## Situação final

| Verificação | Situação |
| :--- | :--- |
| Testes funcionais, gráficos e instrumentados no Linux | Aprovados; resultados registrados nas tabelas e nos JSON |
| Instalação permanente do JAR, montagem conjunta e atualização na IDE | Verificadas na GUI-04 |
| Uso direto do simulador pela dupla | Realizado durante o desenvolvimento e os testes |
| Instalação das dependências numa máquina nova | Pendente; instruções conferidas, sem execução integral |
| Instalação e execução no Windows | Pendente; nenhum resultado específico dessa plataforma foi informado |