# Ficha técnica — CleanMIPS

## Identificação

O CleanMIPS é um simulador interativo de robô aspirador desenvolvido em Assembly MIPS por Luiz Moloni e Breno Silveira, para a disciplina Arquitetura e Organização de Computadores da UNIFESP — ICT, sob orientação da Prof.ª Denise Stringhini. A execução utiliza o MARS 4.5, com pseudoinstruções habilitadas e delayed branching desabilitado.

O objetivo é aplicar decisões, laços, procedimentos e acesso à memória em uma simulação controlada pelo usuário. O robô percorre um mapa fixo, limpa sujeiras automaticamente e utiliza uma bateria recarregável. Para vencer, precisa limpar o ambiente e retornar à estação.

## Organização e fluxo de execução

O programa está dividido em dois arquivos. `src/mapa.asm` declara a matriz, as dimensões, as coordenadas, a bateria e os contadores. `src/robo.asm` contém mensagens, buffer de entrada, fonte do HUD, fluxo principal, seis procedimentos do núcleo e sete procedimentos gráficos. A diretiva `.globl` permite compartilhar os dados entre os arquivos, que precisam ser montados conjuntamente.

Em `main`, a pilha é alinhada a 8 bytes, as boas-vindas são impressas e o mapa é exibido no console e na memória do Bitmap Display. O laço principal apresenta o menu, chama `ler_comando` e seleciona a operação. Depois de um movimento válido, o programa mostra bateria e contador de limpeza, atualiza as duas representações do mapa e chama `verificar_fim`. Se a missão continuar, retorna ao menu. A renderização gráfica não depende de a ferramenta estar aberta.

Consultas e recargas também retornam ao menu. Após uma recarga bem-sucedida, `desenhar_hud` atualiza as barras sem redesenhar o mapa e `desenhar_feedback` apresenta o aviso. Bloqueios por parede ou borda chamam apenas o feedback. Após a verificação do fim, vitória e derrota apresentam seu indicador sem novo redesenho. Os dois resultados e a saída voluntária convergem para o rótulo `finalizar`, que apresenta a mensagem correspondente, chama `mostrar_estado` e encerra pela syscall 10. `finalizar` é um trecho de controle sem retorno, não um procedimento chamado com `jal`. O mesmo vale para rótulos auxiliares como `loop_menu`, `status_mov` e `valida_destino`.

## Estruturas de dados e endereçamento

A matriz tem seis linhas e seis colunas, armazenadas em ordem de linhas como 36 bytes consecutivos. As seis diretivas `.ascii` não adicionam terminadores entre linhas. Cada byte representa uma célula: `.` livre, `#` parede, `*` sujeira ou `B` base. Inicialmente existem 22 células livres, cinco paredes, oito sujeiras e uma base.

As variáveis numéricas usam `.word`, com 32 bits por valor:

| Variável | Valor inicial | Responsabilidade |
| :--- | :---: | :--- |
| `bateria` | 30 | Energia disponível |
| `sujeirasRestantes` | 8 | Sujeiras ainda presentes no mapa |
| `limpas` | 0 | Células com sujeira já limpas |
| `mapa_linhas`, `mapa_colunas` | 6, 6 | Dimensões do ambiente |
| `robo_linha`, `robo_coluna` | 0, 0 | Posição atual, com índices começando em zero |

O endereço de uma célula é calculado por:

```text
endereço = base_do_mapa + linha × mapa_colunas + coluna
```

Como cada célula ocupa um byte, não há multiplicação adicional pelo tamanho do elemento. A leitura utiliza `lbu`. Ao entrar em sujeira, `sb` grava `.` no mesmo endereço, e os dois contadores são atualizados com `lw`, aritmética inteira e `sw`. Uma nova passagem pela célula limpa não altera os contadores.

A posição do robô é independente da matriz. `mostrar_mapa` lê a célula e, se suas coordenadas forem as do robô, imprime `R` em vez do conteúdo lido. Não há gravação de `R` na matriz; assim, a base continua armazenando `B`.

Em `robo.asm`, as mensagens usam `.asciiz`, pois a impressão de strings precisa de terminador nulo. O buffer `entrada` reserva 64 bytes com `.space`, incluindo espaço para o terminador usado na leitura.

## Procedimentos

| Procedimento | Parâmetro | Retorno | Responsabilidade |
| :--- | :--- | :--- | :--- |
| `ler_comando` | Nenhum | `$v0`: código ASCII do único caractere, ou -1 para formato inválido | Lê uma linha com syscall 8 e rejeita linha vazia ou caracteres adicionais; o menu valida se o caractere é um comando disponível |
| `mostrar_mapa` | Nenhum | Sem valor de retorno | Percorre linhas e colunas em dois laços, calcula endereços, lê bytes e imprime células com a sobreposição visual do robô |
| `tentar_mover` | `$a0`: 0 cima, 1 esquerda, 2 baixo, 3 direita | `$v0`: 1 movimento válido; 0 bloqueio por parede/borda ou direção inválida; -1 sem energia | Verifica bateria, limites e destino; somente em movimento válido grava coordenadas, desconta energia e realiza a limpeza existente |
| `mostrar_estado` | Nenhum | Sem valor de retorno | Lê coordenadas, bateria e contadores e apresenta o relatório sem modificar o estado |
| `recarregar_bateria` | Nenhum | `$v0`: 1 recarga efetuada; 0 fora da base | Verifica ambas as coordenadas e atribui 30 à bateria somente em (0,0) |
| `verificar_fim` | Nenhum | `$v0`: 0 em andamento; 1 vitória; 2 derrota | Consulta o estado após cada movimento válido e indica se a missão deve terminar |
| `preencher_ret` | `$a0`: x, `$a1`: y, `$a2`: largura, `$a3`: altura, `$t9`: cor | Sem valor de retorno | Percorre as unidades de um retângulo e grava uma palavra de cor por unidade no bitmap |
| `exibir_mapa_grafico` | Nenhum | Sem valor de retorno | Limpa o bitmap, desenha mapa e robô, chama o HUD e apresenta `PRONTO` |
| `desenhar_hud` | Nenhum | Sem valor de retorno | Lê bateria e contadores existentes e desenha divisória, barras, rótulos e números, preservando a caixa de estado |
| `desenhar_feedback` | `$a0`: 0 neutro, 1 bloqueio, 2 recarga, 3 vitória, 4 derrota | Sem valor de retorno; preserva `$v0` | Desenha fundo e mensagem na caixa central; código desconhecido usa `PRONTO` |
| `desenhar_caractere` | `$a0`: x, `$a1`: y, `$a2`: ASCII, `$t9`: cor | Sem valor de retorno | Busca o símbolo na fonte e desenha seus bits acesos em 3×5 unidades; símbolo ausente não desenha |
| `desenhar_texto` | `$a0`: x, `$a1`: y, `$a2`: endereço da string, `$t9`: cor | Sem valor de retorno | Percorre a string até NUL e avança quatro unidades por caractere |
| `desenhar_numero` | `$a0`: x da borda direita, `$a1`: y, `$a2`: inteiro de 0 a 99, `$t9`: cor | Sem valor de retorno | Separa dezenas e unidades e desenha o valor alinhado à direita, sem zero inicial |

O total de sujeiras usado na consulta é `limpas + sujeirasRestantes`. O percentual é calculado por `(limpas × 100) / total`, com divisão inteira e descarte da parte fracionária. Assim, uma célula limpa de oito corresponde a 12%. Se o total for zero, o procedimento apresenta 100% sem executar divisão.

## Renderização e memória do Bitmap Display

Os procedimentos gráficos foram introduzidos no commit `4b34097`. A GUI-02 ampliou a largura para acomodar o painel. A ferramenta deve ser configurada com unidades de 8×8 pixels, área de 512×256 pixels e base em `0x10008000 ($gp)`, resultando em 64×32 unidades. Cada unidade corresponde a uma palavra de quatro bytes, com cor no formato `0x00RRGGBB`.

Em `preencher_ret`, o endereço de uma unidade é:

```text
endereço = 0x10008000 + 4 × (y × 64 + x)
```

O código calcula `y × 64` com `sll` de seis bits, soma x e multiplica o índice por quatro com outro deslocamento de dois bits. Cada `sw` atualiza uma unidade observada pelo Bitmap Display. O valor é gravado diretamente na memória MIPS; a ferramenta do MARS apresenta a imagem dessas escritas.

São utilizadas 2.048 palavras, da primeira em `0x10008000` à última em `0x10009ffc`: 8.192 bytes até `0x10009fff`. O canto (63,31) corresponde a `0x10008000 + 4 × (31 × 64 + 63) = 0x10009ffc`. Essa faixa está abaixo do segmento de dados estáticos, que começa em `0x10010000` na configuração padrão, e não sobrepõe a matriz nem os contadores.

`exibir_mapa_grafico` primeiro preenche as 64×32 unidades de preto. Depois desenha cada célula como um retângulo 4×4, na origem `(1 + coluna × 5, 1 + linha × 5)`, deixando separações pretas. As cores são `0x00F0F0F0` para livre, `0x00404040` para parede, `0x00FFA500` para sujeira e `0x0050C850` para base. Desenha o robô em vermelho `0x00DC3232`, com tamanho 2×2 e origem `(2 + coluna × 5, 2 + linha × 5)`, e então chama `desenhar_hud` e `desenhar_feedback` com código zero. O redesenho completo termina em `PRONTO`, antes da verificação de vitória ou derrota.

O HUD usa somente `preencher_ret`, sem outro mecanismo de escrita gráfica:

| Elemento | Origem (x,y) | Dimensões em unidades | Cor |
| :--- | :---: | :--- | :--- |
| Divisória | (31,1) | 1×29 | `0x00404040` |
| Fundo da bateria | (33,8) | 30×4 | `0x00404040` |
| Bateria disponível | (33,8) | `bateria`×4 | Verde `0x0050C850`; de 1 a 5, âmbar `0x00FFC107` |
| Cabeçalho da bateria | (33,1) | 31×5; `BAT` e valor até x=63 | Branco sobre preto |
| Caixa de estado | (33,13) | 30×7; texto em y=14 | Fundo e texto conforme evento |
| Cabeçalho da limpeza | (33,21) | 31×5; `LIM` e valor até x=63 | Branco sobre preto |
| Fundo do progresso | (33,27) | 24×4 | `0x00404040` |
| Progresso preenchido | (33,27) | `24 × limpas / (limpas + sujeirasRestantes)`×4 | `0x000096DC` |

A largura do progresso usa divisão inteira por `div/mflo`; com oito sujeiras, cada limpeza acrescenta exatamente três unidades. Se o total for zero, considera a barra completa sem dividir por zero, como na consulta textual. Cada fundo é refeito antes de preencher seu valor, permitindo representar reduções de energia e bateria zero sem deixar resíduos. Largura zero não escreve unidades em `preencher_ret`.

Na GUI-03, `desenhar_hud` seleciona âmbar quando `1 <= bateria <= 5`; acima disso mantém verde. Com zero, a largura continua zero, deixando apenas o fundo cinza. A comparação altera somente a cor, sem gravar na bateria ou interferir nos retornos do núcleo.

Na GUI-03.5, o cabeçalho superior mostra `BAT` em x=33 e a bateria antes de `/30`, terminando em x=63. As cinco posições de `30/30` ocupam 19 unidades, de x=45 a x=63; há uma unidade vazia entre `BAT` e esse valor. O cabeçalho inferior mostra `LIM` e `limpas/(limpas + sujeirasRestantes)`. Os campos são limpos antes de desenhar, removendo a dezena anterior na passagem de 10 para 9. Não existem contadores paralelos ou valores numéricos fixados como strings, exceto a capacidade `/30` já definida pelo projeto.

`desenhar_feedback` ocupa o retângulo de origem (33,13), com largura 30 e altura 7. `PRONTO` tem seis caracteres e começa em x=36; as outras mensagens têm sete e começam em x=34. Todos usam y=14, deixando margens dentro da caixa. Usa texto branco sobre preto para `PRONTO`, preto sobre laranja `0x00FFA500` para `TRAVADO`, preto sobre verde-água `0x0000C8B4` para `RECARGA`, preto sobre verde `0x0050C850` para `VITORIA` e branco sobre vermelho `0x00DC3232` para `DERROTA`.

O evento não ganha uma variável persistente: sua imagem permanece no framebuffer até ser substituída. O redesenho completo volta a `PRONTO` na inicialização e após movimentos válidos. Bloqueios e recargas aceitas substituem a mensagem; consultas, entradas inválidas, recargas rejeitadas e falta de energia a preservam. `desenhar_hud` isolado não toca a caixa central. Vitória e derrota são desenhadas depois de `verificar_fim`, sem redesenho posterior que apague o resultado.

O redesenho completo remove a representação anterior do robô. A célula limpa é lida da própria matriz, sem manter um segundo mapa. Na base, a cor verde permanece ao redor do quadrado vermelho. A rotina não grava `R` na matriz e não altera bateria ou contadores.

As coordenadas passadas ao preenchimento são unidades do bitmap, não pixels físicos. A cor em `$t9` é uma convenção interna das rotinas gráficas. O preenchimento não faz recorte de retângulos fora da tela; todas as chamadas atuais ficam dentro das 64×32 unidades, com bateria entre 0 e 30 e total de oito sujeiras. Os cabeçalhos alcançam x=63 e a barra inferior termina em y=30. Os cálculos dependem dessa configuração e do mapa 6×6. O HUD consulta as variáveis existentes por `lw`, sem criar cópias persistentes nem gravar nelas.

## Fonte bitmap do HUD

A fonte contém 26 símbolos: `0123456789/ABCDEGILMNOPRTV`. São os dígitos, o separador e as 15 letras usadas nos rótulos e nas cinco mensagens. `fonte_chaves` permite localizar o símbolo por comparação de bytes; `fonte_linhas` armazena cinco bytes por símbolo, totalizando 130 bytes. Cada byte usa apenas os bits 2, 1 e 0, correspondentes às três colunas da linha. Por exemplo, 7 em decimal é `111` em binário e acende as três unidades.

`desenhar_caractere` localiza o índice do símbolo, calcula `fonte_linhas + indice × 5` e percorre cinco linhas e três colunas. `lbu` lê a linha; `srlv` desloca a máscara `100` e `and` verifica o bit. Para cada bit aceso, chama `preencher_ret` com tamanho 1×1. Os bits apagados deixam o fundo preparado pelo chamador. Assim, o cálculo do framebuffer continua concentrado em uma única rotina.

`desenhar_texto` lê uma string terminada em NUL e avança quatro unidades: três da letra e uma de separação. Uma mensagem de sete caracteres ocupa `7 × 4 - 1 = 27` unidades e cabe na caixa de 30. Em pixels físicos, cada letra ocupa 24×40 no display configurado. A fonte não implementa acentos, minúsculas ou um alfabeto completo; símbolos ausentes não desenham, mantendo o avanço do texto.

`desenhar_numero` atende inteiros de 0 a 99, suficientes para os valores atuais. Divide por 10, usa o resto como unidade e guarda o quociente antes da chamada aninhada. Converte cada dígito somando o ASCII de `0`, sem syscalls do console ou buffer de conversão. Valores menores que 10 desenham apenas uma posição. A limpeza mostra os dados atuais, com uma posição para cada contador de 0 a 8; esse layout não prevê totais maiores em outros mapas.

## Registradores, pilha e entrada/saída

`$a0` transmite a direção para `tentar_mover` e os argumentos de impressão das syscalls. `$v0` seleciona os serviços e transporta os retornos dos procedimentos. Os registradores `$t` armazenam valores temporários; o chamador não depende de sua preservação. `jal` guarda o endereço de retorno em `$ra`, e `jr $ra` retoma a execução.

Os seis procedimentos do núcleo e `preencher_ret` não fazem chamadas aninhadas por `jal`. Os que usam apenas temporários não precisam criar um quadro de pilha. `tentar_mover` usa `$s0` e `$s1` para as coordenadas e mantém o salvamento existente de `$ra`. Seu quadro ocupa 16 bytes:

| Deslocamento a partir de `$sp` | Conteúdo |
| :---: | :--- |
| 0 | Valor anterior de `$s1` |
| 4 | Valor anterior de `$s0` |
| 8 | Endereço de retorno em `$ra` |
| 12 | Espaço de alinhamento |

Todos os caminhos de saída de `tentar_mover` passam por `fim_mover`, que restaura os registradores e libera os 16 bytes. O alinhamento inicial em `main` e o tamanho do quadro mantêm `$sp` múltiplo de 8. Como `main` e a finalização encerram por syscall 10, não precisam retornar a um chamador.

`exibir_mapa_grafico` chama `preencher_ret`, `desenhar_hud` e `desenhar_feedback` por `jal`. Para preservar seu endereço de retorno e os registradores usados nos laços, reserva 24 bytes: `$s4` em 0, `$s3` em 4, `$s2` em 8, `$s1` em 12, `$s0` em 16 e `$ra` em 20. Ao terminar, restaura os seis valores e libera o quadro. `desenhar_hud` reserva oito bytes, salva `$ra` em 4 e não usa registradores `$s`. `preencher_ret` utiliza `$t0` a `$t5`, não altera registradores `$s` e retorna por `jr $ra`. O HUD carrega e calcula os valores após as chamadas que poderiam sobrescrever seus temporários.

Os procedimentos com texto preservam seus dados durante as chamadas aninhadas:

| Procedimento | Quadro | Registradores salvos |
| :--- | ---: | :--- |
| `desenhar_feedback` | 16 bytes | `$s0`–`$s2` e `$ra`, para mensagem, posição e cor |
| `desenhar_caractere` | 32 bytes | `$s0`–`$s5` e `$ra`; quatro bytes de alinhamento |
| `desenhar_texto` | 16 bytes | `$s0`–`$s2` e `$ra`, para posição e endereço da string |
| `desenhar_numero` | 16 bytes | `$s0`–`$s2` e `$ra`, para posição e dezena |

Todos os quadros mantêm o alinhamento de oito bytes. As rotinas gráficas preservam `$v0`. A cor em `$t9` é preservada especificamente por `preencher_ret`, `desenhar_caractere`, `desenhar_texto` e `desenhar_numero`, conforme o contrato interno; os demais temporários não são considerados preservados. Os pontos de chamada carregam a mensagem do console depois do desenho. Os desvios sobre os resultados de `tentar_mover`, `recarregar_bateria` e `verificar_fim` continuam ocorrendo antes das chamadas gráficas.

Os conteúdos da disciplina aparecem diretamente na implementação:

- `lw/sw` acessam palavras de estado; `lbu/sb` acessam células de um byte.
- Desvios como `beq`, `bne`, `blez` e formatos estendidos como `bge` implementam decisões, validações e laços.
- `mul`, `mult/mflo`, `addu` e `addiu` calculam endereços e atualizam coordenadas e contadores; `div/mflo` calcula o progresso.
- `li`, `la`, `move` e outros formatos estendidos justificam manter pseudoinstruções habilitadas.

Os serviços utilizados são as syscalls 1 (inteiro), 4 (string), 8 (leitura de string), 10 (encerramento) e 11 (caractere). A leitura textual evita conversão numérica de comandos inválidos. Mensagens em ASCII facilitam sua exibição no console.

## Dimensão do código

A contagem estática foi atualizada em 30/11/2026 na GUI-03.5, desenvolvida a partir de `f97ddd4`:

| Categoria de linha | `robo.asm` | `mapa.asm` | Total |
| :--- | ---: | ---: | ---: |
| Instruções, incluindo pseudoinstruções | 595 | 0 | 595 |
| Diretivas | 59 | 17 | 76 |
| Comentários em linhas próprias | 60 | 8 | 68 |
| Linhas vazias | 84 | 3 | 87 |
| Rótulos sem instrução ou diretiva | 79 | 1 | 80 |
| Total físico | 877 | 29 | 906 |

Cada linha de instrução foi contada uma vez, sem contar comentários ao final da linha. Declarações com rótulo e diretiva foram classificadas como diretivas. As contagens anteriores eram 271 no núcleo, 356 na GUI-01, 400 na GUI-02 e 434 na GUI-03; a GUI-03.5 acrescentou 161 linhas de instruções. A contagem não inclui dados, comentários ou preenchimento e não corresponde à quantidade de instruções de máquina após a expansão de pseudoinstruções nem à contagem dinâmica de uma execução.

A GUI-04 conferiu essa contagem sobre `c826616`, sem modificar nenhum arquivo Assembly: permanecem 595 linhas de instruções e 13 procedimentos.

## Integração com a IDE do MARS

A GUI-04 exercitou os comandos pela IDE original, com uma entrada por vez no Run I/O. Capturas dos pixels da janela confirmaram o HUD atualizado enquanto a syscall 8 aguardava a próxima entrada. Não foi necessário alterar as rotinas de desenho, suas chamadas ou as regras do núcleo. A velocidade máxima foi suficiente para atualizar os indicadores entre comandos, sem pausas adicionadas ao programa.

Foi reproduzido um bloqueio ao abrir o Bitmap Display depois de iniciar o programa e deixá-lo aguardando entrada. O registro de threads e o código incluído no JAR mostram a causa: `Simulator` mantém `Globals.memoryAndRegistersLock` durante a syscall; a entrada espera uma resposta de `MessagesPane.Asker`; ao construir seu botão de conexão, a ferramenta tenta obter a mesma trava na thread gráfica. A IDE deixa de processar a entrada necessária para liberar a simulação. Trata-se da integração interna do MARS, sem relação com as convenções dos procedimentos MIPS.

A preparação anterior ao Go evita essa condição. Se a ferramenta ainda não foi aberta, a recuperação verificada foi encerrar com `Q`, abrir e conectar o Bitmap Display e então usar Run > Reset e Go. O Reset da própria ferramenta apenas limpa sua grade visual: não executa novamente o Assembly. As instruções e os resultados estão em [testes.md](testes.md).

## Decisões e limitações

O mapa fixo e o controle pelo console mantêm o projeto concentrado em memória e fluxo de controle. O Bitmap Display acrescenta uma visualização das mesmas células, sem mudar os controles. A limpeza automática faz parte da movimentação: não existe comando separado para limpar. A recarga depende de uma solicitação do usuário e não ocorre automaticamente ao chegar à base.

A vitória exige limpeza completa e retorno a (0,0). Fora da base, bateria zero causa derrota mesmo que toda a sujeira já tenha sido removida. Na base, zero de bateria com sujeira restante permite recarregar. A consulta não altera essas regras nem os dados.

Não há navegação automática, previsão de energia para retornar, reinício interno, animações, temporizadores ou sons. Os textos gráficos limitam-se ao HUD descrito. O percurso mínimo para limpar o mapa e voltar à base tem 24 movimentos, verificado por busca exaustiva; a rota foi executada no MARS. As etapas GUI-03.5 e GUI-04 verificaram o desenho e sua atualização durante a espera por comandos. A GUI-04 mediu intervalos do auxiliar entre envio e próxima entrada, sem realizar um estudo de desempenho ou cintilação.
