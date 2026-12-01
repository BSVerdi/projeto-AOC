# Testes do CleanMIPS

## Ambiente e evidências

Este documento consolida os testes de integração e regressão executados em 30/11/2026. Os cenários do Incremento 07 correspondem ao núcleo em `e4f5362`; o Incremento 08 consolidou os registros. A GUI-01 validou o mapa gráfico em `02c6e98`; a GUI-02 ampliou o display e acrescentou o painel a partir de `61f4a3a`; a GUI-03 acrescentou avisos a partir de `086a77b`. A GUI-03.5 inclui rótulos, números e mensagens, desenvolvidos a partir de `f97ddd4`. A GUI-04 verifica a atualização durante a execução na IDE, sobre `c826616`, sem alterações no Assembly.

As execuções do núcleo ocorreram no MARS 4.5 por terminal no Linux. O ambiente de revisão é Ubuntu 24.04, com OpenJDK 21.0.13.1. Foram utilizadas pseudoinstruções, delayed branching desabilitado e montagem conjunta de `robo.asm` e `mapa.asm`. O Bitmap Display foi exercitado adicionalmente em janela nas etapas GUI-01 a GUI-04. Na GUI-04, a automação usou o Run I/O da IDE original; instalação em máquina nova e conferência manual por uma pessoa permanecem pendentes.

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

A contagem anterior de 271 linhas de instruções refere-se ao núcleo sem as rotinas gráficas; a GUI-01 possuía 356, a GUI-02, 400, e a GUI-03, 434. A versão atual possui 595, conforme a análise estática detalhada na [ficha técnica](ficha-tecnica.md). A busca exaustiva por posição e conjunto de sujeiras visitadas confirmou o mínimo de 24 movimentos para limpar e voltar à base. Essas duas verificações são distintas dos testes executados no MARS.

Na consolidação documental, as opções `p`, `sm`, `nc`, `me`, `ae1` e `se2` foram conferidas no help do JAR e no [manual oficial](https://dpetersanderson.github.io/Help/MarsHelpCommand.html). Os nomes das opções da interface foram conferidos na documentação e no código do MARS. Essa consulta documental não substitui testes visuais; a execução do Bitmap Display está registrada abaixo.

## Histórico e pendências

As validações anteriores de menu, matriz, consulta, energia e encerramento foram reunidas nos cenários atuais para evitar repetir resultados de versões provisórias. No Incremento 04 também foram verificados total zero de sujeiras e limpeza completa em cópias de teste com contadores ajustados; esses casos não integram as 21 execuções com o mapa original descritas acima.

As observações foram registradas a partir das execuções e dos logs/dumps produzidos na revisão. Os artefatos de diagnóstico não estão versionados; as sequências deste documento permitem reproduzir os cenários principais sem depender do ambiente de testes original.

| Verificação | Situação |
| :--- | :--- |
| Núcleo da simulação por terminal no Linux | 21 cenários aprovados e repetidos até a GUI-04 |
| Instalação das dependências e download em uma máquina Linux nova | Pendente de execução integral; comandos conferidos com as fontes oficiais |
| Bitmap Display original em janela no Linux | Aprovado até a GUI-04, incluindo atualização na IDE enquanto aguarda entrada |
| Montagem e uso da IDE original por automação | Aprovado na GUI-04 |
| Percurso manual completo pela IDE, realizado por uma pessoa | Pendente; a automação da IDE não foi classificada como teste manual |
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

## GUI-03 — Feedback visual dos eventos

### Método

A revisão partiu de `086a77b`, confirmado como a referência de `main` no GitHub. Foram revisadas as rotinas, as áreas gráficas, os pontos de chamada, os testes e as capturas anteriores. A alteração local já existente em `uso-ia.md` foi preservada.

Os testes executaram o Assembly no MARS 4.5 com a ferramenta original `mars.tools.BitmapDisplay` aberta em janela no Linux, conectada antes da simulação. A configuração permaneceu em 512×256 pixels, unidades 8×8, base `0x10008000`. Um auxiliar automatizou as entradas, as seleções da ferramenta e a captura do componente original; não desenhou o mapa nem os avisos em outra biblioteca.

Em cada execução, as 2.048 palavras do framebuffer foram comparadas com as cores e a geometria esperadas, incluindo a cor da bateria e o evento esperado para a sequência. Os 131.072 pixels do componente original foram comparados com essa memória. As sentinelas em `0x10007ffc` e `0x1000a000` permaneceram intactas. Também foram conferidos posição, bateria e contadores finais. As sete capturas selecionadas foram inspecionadas visualmente.

### Resultados observados

Cada execução começou com o mapa e os valores originais. `Q` foi acrescentado aos casos sem fim automático para capturar o último desenho; não cria outro aviso. A rota V e as repetições seguem a notação dos testes anteriores.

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
| F10 — Integridade | Comparações do framebuffer e chamador instrumentado | Estado, matriz, limites, áreas, registradores e retorno preservados | Todos os controles passaram; detalhes abaixo | Aprovado |
| F11 — Regressão | 21 cenários do núcleo, com a ferramenta fechada | Mesmos consumos, mensagens, dados e encerramentos | Todos passaram, incluindo consultas, entradas longas e movimentos bloqueados | Aprovado |

F01–F09 reúnem **18 execuções com o Bitmap Display conectado**. As comparações de pixels, palavras e sentinelas passaram em todas. A bateria baixa permaneceu proporcional à energia real; a área de evento não substituiu as barras.

### Ensaios técnicos

**F10 — Procedimentos:** uma cópia temporária do Assembly foi executada no MARS com sentinelas em `$s0`–`$s7` e um chamador alinhado. Foram exercitados os códigos de feedback 0, 1, 2, 3, 4, 99 e -1. Após cada chamada, foram conferidos os registradores preservados, `$sp`, `$v0` e a retomada do chamador. As 2.048 palavras foram verificadas para confirmar que somente o retângulo de eventos mudou para a cor esperada; códigos desconhecidos retornaram ao preto. Os 64 bytes contendo as variáveis do núcleo e a matriz permaneceram iguais após o redesenho, o HUD e os sete avisos.

A instrumentação verificou o alinhamento de oito bytes dentro dos quatro procedimentos gráficos e os argumentos de cada chamada a `preencher_ret`: coordenadas e dimensões não negativas, `x + largura <= 64` e `y + altura <= 32`. As chamadas passaram. Esse código de diagnóstico ficou fora do repositório.

**Análise estática:** a faixa em (33,14), de tamanho 30×4, fica entre a bateria em y=8–11 e o progresso em y=20–23. O endereço inicial e o cálculo do framebuffer permaneceram iguais; a faixa válida continua de `0x10008000` a `0x10009fff`, com última palavra em `0x10009ffc`. Não foram criadas variáveis persistentes de evento nem cópias do estado. As rotinas do núcleo e a matriz não receberam alterações. As mensagens são carregadas depois dos desenhos, e os resultados do núcleo são avaliados antes das chamadas gráficas.

**F11 — Núcleo:** os 21 cenários T01–T08, A01–A09 e B1–B4 foram repetidos com as novas chamadas ativas e o Bitmap Display fechado. A verificação comparou cada mapa textual, relatório, mensagem, quantidade de menus e dump dos dados com os resultados anteriores. Os sete caminhos instrumentados de `tentar_mover` também passaram, com os mesmos retornos e alinhamento. O programa continua funcionando pelo console independentemente da ferramenta gráfica.

### Evidências e pendências

As sete imagens em [evidencias/gui-03](evidencias/gui-03/) são capturas reais do componente original: inicialização, bateria baixa, bloqueio, aviso limpo, recarga, vitória e derrota. A inicial inclui a configuração; as demais mostram a área gráfica 512×256.

## GUI-03.5 — Rótulos, números e mensagens no HUD

### Método e referência

A referência `main` foi consultada no GitHub e permaneceu em `f97ddd4`. Foram lidos os arquivos Assembly e revisadas as capturas das três etapas anteriores. O painel anterior mostrava barras e faixas sem identificação textual; a revisão acrescentou `BAT`, `LIM`, os valores atuais e as cinco mensagens, mantendo o mapa e o dimensionamento.

O JAR oficial do MARS 4.5 foi baixado novamente para o ambiente de testes. A ferramenta original `mars.tools.BitmapDisplay` foi aberta em janela no Linux, configurada em 512×256, unidades 8×8 e base `0x10008000` e conectada antes da execução. Um auxiliar automatizou configuração, entradas, verificação e captura do componente original. O desenho efetivo continuou sendo feito pelo Assembly.

Em cada execução gráfica, foram comparadas as 2.048 palavras com uma referência de geometria, cores e padrões da fonte, e os 131.072 pixels do componente original com essa memória. Essa referência serviu apenas à comparação; as capturas não foram geradas por ela. Sentinelas em `0x10007ffc` e `0x1000a000` verificaram as palavras imediatamente fora do framebuffer. Também foram conferidos posição, bateria e contadores finais.

### Casos solicitados

Os comandos continuam sendo digitados um por linha. Cada caso começa em uma nova execução; `Q` captura a última imagem nos cenários que não encerram automaticamente. A rota V é a sequência de 24 movimentos já documentada.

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
| U09 — Memória e convenções | Dois executáveis instrumentados: fonte e números | Dados, retorno, registradores e pilha preservados; desenhos dentro dos limites | 26 símbolos, valores 0–30 e 99, chamadas aninhadas e comparações completas passaram; detalhes abaixo | Aprovado |
| U10 — Regressão | 21 cenários do núcleo e cenários gráficos anteriores com os novos critérios | Mesmo comportamento; mapa preservado; aparência conforme o novo HUD | Console e estado idênticos a `f97ddd4` nos 21 cenários; 26 execuções gráficas aprovadas | Aprovado |

### Cobertura das 26 execuções gráficas

Além dos casos principais, foram verificadas as seguintes variações. Todas terminaram com os valores e a mensagem esperados, incluindo as 2.048 palavras e os 131.072 pixels:

| Objetivo | Sequências, uma execução por sequência |
| :--- | :--- |
| Atualização e limpeza sem duplicação | `D D E Q`; `d d a d e q` |
| Limites e transição de dígitos | `(D A) × 12`, depois `E Q`; o mesmo seguido de `D E Q`; `(D A) × 14`, depois `D E Q`; `(D A) × 15`, depois `E Q`; `(D A) × 10`, depois `E Q`; o mesmo seguido de `D E Q` |
| Parede, borda, remoção e persistência do aviso | `S D E Q`; `W E Q`; `S D W E Q`; `S D`, depois `9`, `WW`, linha vazia, `E Q` |
| Recarga e comportamento do aviso | `D A R E Q`; `D D A A R E Q`; `D A R D E Q`; `D R E Q`; `S D R E Q`; `(D A) × 15`, depois `R E Q` |
| Estados finais | Rota V; `(D A) × 3` seguido da rota V; `D D` seguido de `(A D) × 14`; primeiros 22 movimentos da rota V seguidos de `(A D) × 4` |
| Geometria do mapa, célula limpa e falta de energia | `D D S Q`; `D D A Q`; `(D A) × 15`, depois `W S A D E Q` |

A execução inicial `Q` completa as 26. Os casos de recarga mantiveram os contadores, inclusive `1/8` depois de limpar e retornar. Recarga rejeitada preservou `PRONTO` ou o `TRAVADO` anterior. Um movimento válido removeu tanto o aviso de bloqueio quanto o de recarga. A vitória com zero exibiu `0/30`, `8/8` e `VITORIA`; a derrota com o mapa limpo exibiu `0/30`, `8/8` e `DERROTA`. Zero na base continuou permitindo consulta e recarga, sem mostrar bloqueio por parede.

### Ensaios de memória, fonte e registradores

**U09 — Execução no MARS:** cópias temporárias do Assembly verificaram alinhamento dentro dos sete procedimentos gráficos e os limites de cada chamada a `preencher_ret`: coordenadas e dimensões não negativas, `x + largura <= 64` e `y + altura <= 32`. Um chamador com sentinelas em `$s0`–`$s7` conferiu sua preservação, `$sp`, `$v0` e o retorno após chamadas ao redesenho, HUD, feedback, caractere, texto e número.

Foram exercitados os códigos de feedback 0–4, 99 e -1. Depois de desenhar `RECARGA`, o HUD isolado foi chamado e suas 2.048 palavras foram comparadas com uma cópia anterior: a imagem ficou idêntica, incluindo o aviso. Os 64 bytes das variáveis do núcleo e da matriz e as sentinelas externas permaneceram intactos.

Um ensaio desenhou os 26 símbolos em posições separadas, uma string `BAT`, uma string vazia e caracteres ausentes (`?` e espaço). Outro desenhou os números de 0 a 30 e 99, alinhados à direita. Os dois dumps de 2.048 palavras corresponderam aos padrões esperados, sem sobreposição ou unidades adicionais. Um `8` em (61,27) alcançou o canto (63,31), incluindo a última palavra `0x10009ffc`, sem ultrapassar a tela. Esses ensaios ficaram fora do código do repositório.

**Análise estática:** o mapa e os seis procedimentos do núcleo foram preservados. O framebuffer continua com 8.192 bytes, de `0x10008000` a `0x10009fff`; todas as escritas gráficas continuam em `preencher_ret`. Rótulos e números ocupam y=1–5 e y=21–25; a caixa ocupa y=13–19; as barras ficam em y=8–11 e y=27–30. A fonte usa 130 bytes, além das chaves e strings, no segmento de dados estáticos, sem sobreposição com o framebuffer. A contagem foi atualizada para 595 linhas de instruções.

**U10 — Comparação com a referência:** cada um dos 21 cenários T01–T08, A01–A09 e B1–B4 foi executado no código atual e numa cópia de `f97ddd4`, com o Bitmap Display fechado. A saída completa do console foi idêntica, incluindo mapas intermediários, relatórios, mensagens e menus. Os dumps dos 64 bytes de estado e matriz também foram iguais; os valores finais corresponderam aos registros anteriores. O limite de segurança dos auxiliares foi definido em cinco milhões de instruções para comportar as chamadas de texto, sem alterar o programa ou suas regras.

### Evidências e limitações

As sete capturas originais estão em [evidencias/gui-03.5](evidencias/gui-03.5/). A inicial inclui as configurações do Bitmap Display; as outras mostram a área gráfica nativa de 512×256. As versões em cinza foram geradas apenas como análise complementar das capturas e ficaram fora do repositório. A avaliação foi feita por inspeção técnica, sem ampliar a imagem para torná-la legível.

A fonte é limitada aos 26 símbolos necessários, números de dois dígitos e posições válidas fornecidas pelo HUD. Não há recorte automático de texto nem suporte a outros mapas ou totais de limpeza maiores.

## GUI-04 — Integração e atualização durante a execução

### Referência, instalação e método

A consulta ao GitHub confirmou `main` em `c826616`. Foram revisados os arquivos Assembly, a fonte, os procedimentos, a documentação e as capturas anteriores. Nenhum defeito no desenho ou nas regras justificou alterar o Assembly. A contagem permanece em 595 linhas de instruções, com os mesmos 13 procedimentos.

O JAR oficial já utilizado foi instalado em `~/Tools/MARS/Mars4_5.jar` e usado na IDE. Java e as demais dependências já estavam disponíveis; não foi executada a instalação de pacotes em uma máquina nova. O ambiente continuou sendo Linux, com OpenJDK 21 e MARS 4.5.

Um auxiliar abriu a IDE original `VenusUI`, abriu `robo.asm`, acionou sua montagem conjunta e o Go e preparou o Bitmap Display original antes da execução. Os comandos foram inseridos individualmente no Run I/O, pelo mecanismo de entrada da IDE, esperando a próxima solicitação antes de continuar. Não foram fornecidos por `System.in` nessa etapa. As janelas permitiram acompanhar console e mapa simultaneamente.

As capturas vieram dos pixels reais do desktop, sem chamar `paint` ou `paintAll` para produzir a imagem. Em seis cenários normais, foram registrados **116 estados**, dos quais **110 com o programa ainda aguardando entrada** e seis depois do encerramento. Os centros das 2.048 unidades gráficas corresponderam à memória em todos eles. A comparação usou os centros porque a captura do desktop reamostra bordas: o primeiro diagnóstico encontrou diferenças nos pixels de borda, mas nenhuma nos centros. Isso foi uma diferença do método de captura, não um erro do framebuffer.

Essa execução é **automação da IDE**, não teste manual por uma pessoa. A validação humana foi solicitada, mas não há resultado registrado nesta revisão. Os dados estão em [resultados-ide.json](evidencias/gui-04/resultados-ide.json).

### Casos V01–V08 na IDE

Cada cenário começa com o estado original. Os avisos foram observados antes de enviar o próximo comando, com o campo de entrada ativo e a simulação ainda em execução.

| Caso | Sequência | Resultado esperado e observado | Situação |
| :--- | :--- | :--- | :--- |
| V01 — Inicialização | Go, sem comando prévio | Mapa 6×6, robô na base, `BAT 30/30`, `PRONTO`, `LIM 0/8`, barras correta e vazia; [captura com console aguardando](evidencias/gui-04/inicial.png) | Aprovado na automação da IDE |
| V02 — Atualização imediata | `D D E Q` | Primeiro movimento: (0,1), 29/30, 0/8; segundo: (0,2), 28/30, 1/8; `PRONTO` antes da entrada seguinte e consulta coerente | Aprovado na automação da IDE |
| V03 — Bloqueio e persistência | `S D E W`, no cenário `S D E W R D Q` | `D` manteve (1,0), 29/30 e mostrou `TRAVADO`; aviso permaneceu após um segundo de observação e durante `E`; `W` voltou à base, 28/30 e `PRONTO`; [captura durante a espera](evidencias/gui-04/bloqueio-aguardando.png) | Aprovado na automação da IDE |
| V04 — Recarga e persistência | `D A R E D Q` | `R` restaurou 30/30 e mostrou `RECARGA`; aviso permaneceu durante a espera e consulta; `D` retornou a `PRONTO`, em (0,1), com 29/30; [captura](evidencias/gui-04/recarga-aguardando.png) | Aprovado na automação da IDE |
| V05 — Energia | `(D A) × 15`, depois `E W R E Q` | 6 verde, 5 e 1 âmbar, zero na base sem derrota; `W` rejeitado por energia sem falso `TRAVADO`; `R` recuperou 30/30 e `RECARGA`; [captura com 5](evidencias/gui-04/bateria-baixa.png) | Aprovado na automação da IDE |
| V06 — Vitória | Rota V | (0,0), 6/30, 8/8 e `VITORIA`; console apresentou relatório e encerramento automático; imagem permaneceu com o programa terminado; [captura](evidencias/gui-04/vitoria.png) | Aprovado na automação da IDE |
| V07 — Derrota | `D D`, depois `(A D) × 14` | (0,2), 0/30, 1/8 e `DERROTA`; relatório, encerramento automático e desenho final preservado; [captura](evidencias/gui-04/derrota.png) | Aprovado na automação da IDE |
| V08 — Saída voluntária | `Q` nos cenários sem fim automático | Relatório e saída voluntária, sem vitória ou derrota indevida; última imagem preservada | Aprovado na automação da IDE |

O intervalo de um segundo foi apenas uma observação do auxiliar para verificar persistência; não foi inserido no programa MIPS. Os seis cenários normais foram inicializados separadamente: bloqueio/recarga, V02, V04, V05, V06 e V07. As saídas voluntárias ocorreram nos quatro primeiros.

### Diferenças investigadas e correções documentais

**Abertura tardia da ferramenta:** iniciar o programa sem Bitmap Display e tentar abri-lo enquanto a syscall 8 aguardava entrada bloqueou a IDE. A primeira tentativa excedeu o limite de 100 segundos do auxiliar. Uma reprodução com registro de threads confirmou a thread gráfica bloqueada em `ConnectButton.disconnect`, chamada durante a construção da ferramenta, e a thread MIPS aguardando a resposta do console. O diagnóstico de threads e as fontes incluídas no JAR confirmam o uso da mesma `Globals.memoryAndRegistersLock` em `Simulator` e `ConnectButton`. A trava da IDE impede a entrada que liberaria a simulação. Não é falha de pilha ou de desenho do CleanMIPS.

**Recuperação antes de abrir a ferramenta:** enquanto o console ainda responde, enviar `Q`, abrir e conectar o Bitmap Display, usar Run > Reset e executar novamente funcionou. O estado inicial foi restaurado e um novo `D` atualizou robô e bateria; [captura após o reinício](evidencias/gui-04/reinicio-conectado.png). Essa sequência foi acrescentada ao README. Se a IDE já estiver bloqueada, essa recuperação por menu não foi validada; a orientação é reabrir o MARS com a preparação anterior ao Go.

**Reset da ferramenta:** o botão Reset do Bitmap Display apagou sua grade visual, mantendo os dados do robô. `E` continuou consultando o estado sem restaurar a imagem; um movimento válido redesenhou mapa e HUD. O README diferencia esse botão de Run > Reset, usado para reiniciar o programa após encerrá-lo.

**Velocidade:** em um teste parcial a 30 instruções/s, 2,5 segundos após enviar `W` o programa ainda processava o comando e não aceitava a próxima entrada. Retornar à velocidade máxima completou o aviso `TRAVADO` e liberou o console. Não foi medido o tempo total de construção do aviso nessa velocidade reduzida. No lote com logs completos de 93 comandos em velocidade máxima, o intervalo entre submissão e próxima entrada ou encerramento variou de 11 a 46 ms, com mediana de 22 ms. São medidas do auxiliar nesse ambiente, não um estudo de desempenho. Não houve evidência que justificasse otimizar o Assembly ou adicionar pausas.

Esses resultados explicam situações em que o aviso parece ausente: ferramenta preparada fora da ordem, imagem apagada pelo Reset da ferramenta, comando ainda em processamento ou aviso substituído pelo movimento seguinte. A atualização com a configuração recomendada foi aprovada. O README ganhou o roteiro manual `S D E W R D Q` e orientações de conexão e velocidade; nenhum recurso gráfico novo foi implementado.

### Regressão, memória e revisão visual

Os **21 cenários funcionais** foram repetidos por terminal e comparados com `c826616`: saída completa do console e os 64 bytes de estado e matriz foram idênticos, com os mesmos resultados finais. Os **26 cenários gráficos da GUI-03.5** também passaram novamente, usando o JAR permanente: 2.048 palavras e 131.072 pixels do componente comparados com os padrões esperados em cada execução. Esse ensaio de imagem é separado das capturas de desktop realizadas durante a espera por entrada.

Os dois ensaios instrumentados de fonte e números foram repetidos e passaram. Confirmaram registradores preservados, `$v0`, `$sp`, retorno, alinhamento de oito bytes, integridade do estado e limites dos retângulos. O HUD isolado preservou a mensagem; os 26 símbolos, números de 0 a 30 e 99 e o canto (63,31) corresponderam aos padrões. A faixa continua em `0x10008000`–`0x10009fff`, com última palavra em `0x10009ffc`. As sentinelas externas permaneceram intactas nos percursos normais da IDE.

A inspeção técnica verificou rótulos, números de um e dois dígitos, borda direita, margens e separação das regiões. O robô permaneceu reconhecível, sem rastros; células limpas e base mantiveram a representação esperada. As cinco mensagens foram inspecionadas em tamanho nativo e em cópias de análise em escala de cinza. Essa inspeção não substitui a avaliação de compreensão por usuários.

### Evidências e situação da entrega

Foram selecionadas sete capturas em [evidencias/gui-04](evidencias/gui-04/), além dos resultados da IDE e da regressão. O dump bruto de threads foi mantido apenas como diagnóstico local. Os resultados dos 21 casos funcionais, 26 gráficos e dois ensaios instrumentados estão em [resultados-regressao.json](evidencias/gui-04/resultados-regressao.json). As imagens com console mostram o Bitmap Display original sobre a área direita da IDE, mantendo o Run I/O visível. A captura de bateria baixa contém apenas a área gráfica 512×256. Não são reconstruções da tela a partir da memória.

| Verificação | Situação final |
| :--- | :--- |
| Uso da IDE e atualização antes de novos comandos no Linux | Aprovado por automação com capturas reais |
| JAR em instalação permanente e montagem conjunta | Executados no Linux |
| Testes funcionais, gráficos e instrumentados | Aprovados |
| Conferência manual por uma pessoa | Pendente; nenhum resultado humano foi declarado como executado |
| Instalação das dependências numa máquina nova | Pendente |
| Instalação e uso no Windows | Pendente; ambiente Windows indisponível |
| Compreensão por usuários iniciantes e percepção de cintilação | Pendentes |

A validação técnica do fluxo recomendado foi concluída. A parte manual humana solicitada para a GUI-04 permanece aberta para a entrega acadêmica. O bloqueio de abertura tardia é uma limitação conhecida do MARS, documentada com a sequência que evita sua ocorrência; não foi alterado o simulador externo nem o código MIPS para ocultá-lo.
