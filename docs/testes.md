# Testes do CleanMIPS

## Ambiente e evidências

Este documento consolida os testes de integração e regressão executados em 30/11/2026. Os cenários do Incremento 07 correspondem ao núcleo em `e4f5362`; o Incremento 08 consolidou os registros. A seção GUI-01 acrescenta a validação da versão gráfica em `02c6e98`, que contém o commit `4b34097`. A GUI-02 registra a ampliação para 512×256 e o painel de indicadores, desenvolvidos a partir de `61f4a3a`.

As execuções do núcleo ocorreram no MARS 4.5 por terminal no Linux. O ambiente de revisão é Ubuntu 24.04, com OpenJDK 21.0.13.1. Foram utilizadas pseudoinstruções, delayed branching desabilitado e montagem conjunta de `robo.asm` e `mapa.asm`. O Bitmap Display foi exercitado adicionalmente em janela na GUI-01 e na GUI-02; instalação em máquina nova e percurso manual completo pela IDE permanecem pendentes.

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

A contagem anterior de 271 linhas de instruções refere-se ao núcleo sem as rotinas gráficas; a GUI-01 possuía 356. A versão atual possui 400, conforme a análise estática detalhada na [ficha técnica](ficha-tecnica.md). A busca exaustiva por posição e conjunto de sujeiras visitadas confirmou o mínimo de 24 movimentos para limpar e voltar à base. Essas duas verificações são distintas dos testes executados no MARS.

Na consolidação documental, as opções `p`, `sm`, `nc`, `me`, `ae1` e `se2` foram conferidas no help do JAR e no [manual oficial](https://dpetersanderson.github.io/Help/MarsHelpCommand.html). Os nomes das opções da interface foram conferidos na documentação e no código do MARS. Essa consulta documental não substitui testes visuais; a execução do Bitmap Display está registrada abaixo.

## Histórico e pendências

As validações anteriores de menu, matriz, consulta, energia e encerramento foram reunidas nos cenários atuais para evitar repetir resultados de versões provisórias. No Incremento 04 também foram verificados total zero de sujeiras e limpeza completa em cópias de teste com contadores ajustados; esses casos não integram as 21 execuções com o mapa original descritas acima.

As observações foram registradas a partir das execuções e dos logs/dumps produzidos na revisão. Os artefatos de diagnóstico não estão versionados; as sequências deste documento permitem reproduzir os cenários principais sem depender do ambiente de testes original.

| Verificação | Situação |
| :--- | :--- |
| Núcleo da simulação por terminal no Linux | 21 cenários aprovados e repetidos com as versões gráficas da GUI-01 e da GUI-02 |
| Instalação das dependências e download em uma máquina Linux nova | Pendente de execução integral; comandos conferidos com as fontes oficiais |
| Bitmap Display original em janela no Linux | Aprovado na GUI-01 e na GUI-02, com execução automatizada e capturas |
| Percurso manual completo de montagem e execução pela IDE | Pendente |
| Instalação e execução no Windows/PowerShell | Pendente; instruções revisadas, sem execução nessa plataforma |
| Acompanhamento manual passo a passo | Pendente; as verificações de registradores utilizaram instrumentação automatizada |

## GUI-01 — Validação do Bitmap Display

### Método e configuração

A revisão de 30/11/2026 partiu do commit `02c6e98`, sem alterações locais. Foram lidos `preencher_ret`, `exibir_mapa_grafico` e seus pontos de chamada. Não foi identificado defeito que justificasse alterar o Assembly.

A ferramenta **original** `mars.tools.BitmapDisplay`, incluída no JAR do MARS 4.5, foi aberta em janela no Linux e conectada antes da simulação. Um auxiliar de teste acionou a mesma construção de interface utilizada pela ferramenta, selecionou unidades 8×8, área 256×256 e base `0x10008000 ($gp)`, e executou os dois arquivos Assembly no simulador. As entradas foram automatizadas pelo console; não houve clique manual nos menus da IDE.

O auxiliar não desenhou células nem substituiu as rotinas MIPS. Capturou o componente visual original do Bitmap Display depois da execução e comparou seus 65.536 pixels com as 1.024 palavras escritas pelo Assembly. A memória do bitmap também foi comparada à geometria e às cores esperadas para a matriz e as coordenadas atuais. Valores sentinela nas palavras imediatamente anterior e posterior aos 4.096 bytes verificaram os limites de escrita.

### Resultados gráficos

Todos os cenários começaram com o mapa e o estado originais. O comando `Q`, quando presente, permitiu capturar a imagem final sem mudar a posição. A rota V e a notação de repetição são as mesmas dos testes do núcleo.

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

G02 reúne três execuções; as demais linhas correspondem a uma execução cada. Assim, foram aprovadas **11 verificações gráficas**. As capturas foram inspecionadas visualmente. Em todas as execuções, as comparações de pixels, das 1.024 palavras e dos limites de escrita passaram. A saída voluntária também foi exercitada nos cenários terminados com `Q`, mantendo a última imagem.

### Regressão e revisão técnica

**G07 — Núcleo funcional:** os 21 cenários T01–T08, A01–A09 e B1–B4 foram repetidos com as chamadas gráficas ativas no Assembly, mas com o Bitmap Display fechado. Todos passaram, incluindo cada mapa textual, consultas, dados da matriz, bateria, contadores e encerramentos. O limite de segurança do executor de testes foi elevado de 100 mil para dois milhões de instruções para comportar o redesenho; nenhuma regra ou instrução do programa foi alterada por isso.

**Registradores:** em uma cópia instrumentada de teste, chamadas a `exibir_mapa_grafico` e `preencher_ret` preservaram sentinelas em `$s0` a `$s7`, o valor de `$sp` e o retorno ao chamador. O quadro de 24 bytes e as chamadas aninhadas mantiveram `$sp % 8 == 0`. Um retângulo 1×1 em (31,31) atingiu a última palavra `0x10008ffc`; o redesenho posterior restaurou o fundo preto. Esse ensaio não alterou o código do repositório.

**Análise estática:** a faixa `0x10008000`–`0x10008fff` não sobrepõe os dados da simulação. Os retângulos 4×4 das células e o robô 2×2 cabem na tela de 32×32 unidades. A matriz é apenas lida pela renderização, com cores calculadas a partir de seus símbolos. Nenhuma mudança foi necessária nas rotinas gráficas ou funcionais.

### Evidências e limitações

As cinco capturas em [evidencias/gui-01](evidencias/gui-01/) foram produzidas pelo componente original do MARS; não são desenhos reconstruídos por outra biblioteca. Os auxiliares apenas configuraram, executaram e verificaram a ferramenta. Logs e diagnósticos adicionais foram produzidos durante a revisão, sem incorporar auxiliares Java/Python ao simulador.

A GUI-01 valida a visualização estática e seu redesenho nos cenários descritos. Não mede desempenho ou cintilação durante cada escrita, nem valida outras dimensões de display. Não foram adicionados painel lateral, animações ou novos controles.

## GUI-02 — Painel de bateria e progresso

### Método e configuração

A implementação partiu de `61f4a3a`, confirmado como a referência de `main` no GitHub antes das alterações. Foram revisadas as duas rotinas gráficas, as chamadas na inicialização e após movimentos, os testes e as capturas da GUI-01. O mapa e as regras do núcleo foram preservados.

A ferramenta original `mars.tools.BitmapDisplay`, do MARS 4.5, foi aberta em janela no Linux, configurada com unidades 8×8, área 512×256 e base `0x10008000 ($gp)` e conectada antes da simulação. O auxiliar automatizou a configuração, as entradas e a captura do componente original; não implementou outra renderização. O Assembly executou os desenhos do mapa e do HUD.

Em cada execução gráfica, foram comparadas as 2.048 palavras do framebuffer com a geometria e as cores esperadas e os 131.072 pixels do componente original com a memória. Sentinelas em `0x10007ffc` e `0x1000a000`, imediatamente fora dos 8.192 bytes do framebuffer, permaneceram intactas. As coordenadas, a bateria e os contadores finais também foram conferidos. As capturas abaixo foram inspecionadas visualmente.

### Cenários solicitados

Os valores da coluna de barras indicam a largura preenchida em unidades gráficas, primeiro bateria de 30 e depois progresso de 24. Cada caso começa com o estado original; a rota V continua sendo a sequência de 24 movimentos documentada acima.

| Teste | Entradas ou método | Resultado esperado | Resultado observado | Situação |
| :--- | :--- | :--- | :--- | :--- |
| H01 — Inicialização | `Q` | Mapa à esquerda, bateria cheia e progresso vazio | (0,0), bateria 30/30, limpas 0/8; barras 30 e 0; [captura](evidencias/gui-02/inicial.png) | Aprovado |
| H02 — Consumo e consulta | `D D E Q` | Bateria 28, uma limpeza, posição (0,2) e consulta coerente | Valores exatos, restantes 7; barras 28 e 3; [captura](evidencias/gui-02/consumo.png) | Aprovado |
| H03 — Limpeza sem duplicação | `D D A D E Q` | Revisitar (0,2) consome energia sem limpar novamente | Bateria 26, limpas 1, restantes 7; barras 26 e 3; [captura](evidencias/gui-02/revisita.png) | Aprovado |
| H04 — Recarga na base | `D D A A R E Q` | Restaurar a barra superior, mantendo o progresso | (0,0), bateria 30, limpas 1, restantes 7; barras 30 e 3; [captura](evidencias/gui-02/recarga.png) | Aprovado |
| H05 — Zero na base | `(D A) × 15`, depois `E Q` | Barra vazia sem derrota, consulta e saída disponíveis | (0,0), bateria 0, limpas 0, restantes 8; barras 0 e 0; saída voluntária; [captura](evidencias/gui-02/zero-base.png) | Aprovado |
| H06 — Vitória | Rota V | Progresso completo e estado final visível | (0,0), bateria 6, limpas 8, restantes 0; barras 6 e 24; vitória automática; [captura](evidencias/gui-02/vitoria.png) | Aprovado |
| H07 — Derrota | `D D`, depois `(A D) × 14` | Bateria vazia e estado final fora da base | (0,2), bateria 0, limpas 1, restantes 7; barras 0 e 3; derrota automática; [captura](evidencias/gui-02/derrota.png) | Aprovado |
| H08 — Memória e convenções | Comparação de framebuffer, sentinelas e chamador instrumentado | Limites, estado, registradores e pilha preservados | Todos os controles passaram; detalhes abaixo | Aprovado |
| H09 — Comandos sem efeito gráfico | Execuções separadas com `W A S D E Q` e com `9`, `WW`, linha vazia, `E e Q` | Somente o movimento válido `S` altera posição e bateria; erros e consultas preservam indicadores | Primeiro caso: (1,0), bateria 29, barras 29 e 0; segundo: estado inicial e barras 30 e 0 | Aprovado |

Foram aprovadas **16 execuções com a ferramenta gráfica conectada**. Além das nove execuções de H01–H07 e H09, passaram sete complementares: `D Q`, `D D Q`, `D D S Q`, `D D A Q`, `D R E Q`, `(D A) × 15` seguido de `E R E Q` e `(D A) × 3` seguido da rota V. Os resultados confirmaram os estados intermediários do robô, a recarga rejeitada fora da base, a recuperação de zero para 30 na estação e a vitória com bateria zero. Nessa última execução, as barras finais foram 0 e 24.

### Memória, registradores e regressão

**H08 — Execução instrumentada:** uma cópia temporária do Assembly chamou `exibir_mapa_grafico`, `desenhar_hud` e `preencher_ret` com sentinelas em `$s0`–`$s7`. Os valores preservados e `$sp` foram restaurados e as chamadas retornaram ao chamador. A instrumentação verificou alinhamento de oito bytes dentro dos três procedimentos, inclusive durante as chamadas aninhadas. A comparação dos 64 bytes de estado e matriz antes e depois do redesenho completo e do HUD isolado não encontrou mudanças.

Um retângulo 1×1 em (63,31) escreveu a cor de teste em `0x10009ffc`, e o redesenho seguinte restaurou essa unidade para preto. O primeiro endereço `0x10008000` e o último foram incluídos nas comparações completas de memória. Um cenário artificial somente na cópia de teste, com bateria e ambos os contadores zerados, verificou o ramo de total zero: o HUD desenhou progresso completo sem divisão por zero e preservou os registradores. Esse cenário não modificou os dados iniciais do repositório.

**Análise estática:** o deslocamento de seis bits calcula a largura 64; o preenchimento inicial cobre 64×32. Os limites das chamadas ficam dentro da tela e o último byte utilizado é `0x10009fff`, abaixo dos dados estáticos em `0x10010000`. O HUD lê `bateria`, `limpas` e `sujeirasRestantes`; todas as escritas gráficas continuam concentradas em `preencher_ret`. O redesenho completo chama o HUD após preencher o fundo, antes de verificar vitória/derrota. A recarga aceita chama o HUD antes da próxima interação. Bloqueios, erros, consulta e recarga rejeitada não chamam a renderização.

**H09 — Regressão do núcleo:** os 21 cenários T01–T08, A01–A09 e B1–B4 foram repetidos no MARS por terminal, com a ferramenta fechada e as novas chamadas gráficas ativas. Todos passaram, comparando cada mapa textual, consulta, mensagem, quantidade de menus e dump dos dados. Foram preservados consumo, limpeza sem duplicação, limites, obstáculos, entradas longas, minúsculas, recarga, vitória, derrota e saída voluntária. Os sete caminhos instrumentados de `tentar_mover` também preservaram os registradores e o alinhamento. O limite do executor permaneceu em dois milhões de instruções.

### Evidências e limitações

As sete imagens em [evidencias/gui-02](evidencias/gui-02/) são capturas reais do componente original do MARS: a inicial inclui as configurações da ferramenta; as demais mostram a área gráfica 512×256. Os auxiliares Java/Python foram usados somente para automação e conferência, fora do código do simulador.

Os testes validam os estados e os desenhos concluídos. Não houve percurso manual completo pela IDE, execução em Windows, medição de desempenho ou avaliação de cintilação durante cada escrita. O HUD não possui textos, alertas, animações ou controles; os valores numéricos continuam disponíveis por `E`. Nenhuma funcionalidade de GUI-03 foi antecipada.
