# Ficha técnica — CleanMIPS

## Identificação

O CleanMIPS é um simulador interativo de robô aspirador desenvolvido em Assembly MIPS por Luiz Moloni e Breno Silveira, para a disciplina Arquitetura e Organização de Computadores da UNIFESP — ICT, sob orientação da Prof.ª Denise Stringhini. A execução utiliza o MARS 4.5, com pseudoinstruções habilitadas e delayed branching desabilitado.

O objetivo é aplicar decisões, laços, procedimentos e acesso à memória em uma simulação controlada pelo usuário. O robô percorre um mapa fixo, limpa sujeiras automaticamente e utiliza uma bateria recarregável. Para vencer, precisa limpar o ambiente e retornar à estação.

## Organização e fluxo de execução

O programa está dividido em dois arquivos. `src/mapa.asm` declara a matriz, as dimensões, as coordenadas, a bateria e os contadores. `src/robo.asm` contém mensagens, buffer de entrada, fluxo principal, seis procedimentos do núcleo e quatro procedimentos gráficos. A diretiva `.globl` permite compartilhar os dados entre os arquivos, que precisam ser montados conjuntamente.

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
| `exibir_mapa_grafico` | Nenhum | Sem valor de retorno | Limpa o bitmap, lê as células da matriz, desenha suas cores, sobrepõe o robô e chama o painel |
| `desenhar_hud` | Nenhum | Sem valor de retorno | Lê bateria e contadores existentes e desenha a divisória e as duas barras, sem alterar o estado |
| `desenhar_feedback` | `$a0`: 0 neutro, 1 bloqueio, 2 recarga, 3 vitória, 4 derrota | Sem valor de retorno; preserva `$v0` | Preenche somente a região de eventos, reutilizando `preencher_ret`; código desconhecido usa neutro |

O total de sujeiras usado na consulta é `limpas + sujeirasRestantes`. O percentual é calculado por `(limpas × 100) / total`, com divisão inteira e descarte da parte fracionária. Assim, uma célula limpa de oito corresponde a 12%. Se o total for zero, o procedimento apresenta 100% sem executar divisão.

## Renderização e memória do Bitmap Display

Os procedimentos gráficos foram introduzidos no commit `4b34097`. A GUI-02 ampliou a largura para acomodar o painel. A ferramenta deve ser configurada com unidades de 8×8 pixels, área de 512×256 pixels e base em `0x10008000 ($gp)`, resultando em 64×32 unidades. Cada unidade corresponde a uma palavra de quatro bytes, com cor no formato `0x00RRGGBB`.

Em `preencher_ret`, o endereço de uma unidade é:

```text
endereço = 0x10008000 + 4 × (y × 64 + x)
```

O código calcula `y × 64` com `sll` de seis bits, soma x e multiplica o índice por quatro com outro deslocamento de dois bits. Cada `sw` atualiza uma unidade observada pelo Bitmap Display. O valor é gravado diretamente na memória MIPS; a ferramenta do MARS apresenta a imagem dessas escritas.

São utilizadas 2.048 palavras, da primeira em `0x10008000` à última em `0x10009ffc`: 8.192 bytes até `0x10009fff`. O canto (63,31) corresponde a `0x10008000 + 4 × (31 × 64 + 63) = 0x10009ffc`. Essa faixa está abaixo do segmento de dados estáticos, que começa em `0x10010000` na configuração padrão, e não sobrepõe a matriz nem os contadores.

`exibir_mapa_grafico` primeiro preenche as 64×32 unidades de preto. Depois desenha cada célula como um retângulo 4×4, na origem `(1 + coluna × 5, 1 + linha × 5)`, deixando separações pretas. As cores são `0x00F0F0F0` para livre, `0x00404040` para parede, `0x00FFA500` para sujeira e `0x0050C850` para base. Desenha o robô em vermelho `0x00DC3232`, com tamanho 2×2 e origem `(2 + coluna × 5, 2 + linha × 5)`, e então chama `desenhar_hud`. Assim, o preenchimento do fundo não apaga o painel.

O HUD usa somente `preencher_ret`, sem outro mecanismo de escrita gráfica:

| Elemento | Origem (x,y) | Dimensões em unidades | Cor |
| :--- | :---: | :--- | :--- |
| Divisória | (31,1) | 1×29 | `0x00404040` |
| Fundo da bateria | (33,8) | 30×4 | `0x00404040` |
| Bateria disponível | (33,8) | `bateria`×4 | Verde `0x0050C850`; de 1 a 5, âmbar `0x00FFC107` |
| Fundo do progresso | (33,20) | 24×4 | `0x00404040` |
| Progresso preenchido | (33,20) | `24 × limpas / (limpas + sujeirasRestantes)`×4 | `0x000096DC` |

A largura do progresso usa divisão inteira por `div/mflo`; com oito sujeiras, cada limpeza acrescenta exatamente três unidades. Se o total for zero, considera a barra completa sem dividir por zero, como na consulta textual. Cada fundo é refeito antes de preencher seu valor, permitindo representar reduções de energia e bateria zero sem deixar resíduos. Largura zero não escreve unidades em `preencher_ret`.

Na GUI-03, `desenhar_hud` seleciona âmbar quando `1 <= bateria <= 5`; acima disso mantém verde. Com zero, a largura continua zero, deixando apenas o fundo cinza. A comparação altera somente a cor, sem gravar na bateria ou interferir nos retornos do núcleo.

`desenhar_feedback` ocupa o retângulo de origem (33,14), com largura 30 e altura 4. As barras ficam em y=8–11 e y=20–23; o aviso fica em y=14–17, sem sobreposição. Usa preto para neutro, laranja `0x00FFA500` para bloqueio, verde-água `0x0000C8B4` para recarga, verde `0x0050C850` para vitória e vermelho `0x00DC3232` para derrota.

O evento não ganha uma variável persistente: sua cor permanece no framebuffer até ser substituída. O preenchimento preto do redesenho completo limpa o aviso na inicialização e após movimentos válidos. Bloqueios e recargas aceitas substituem a faixa; consultas, entradas inválidas, recargas rejeitadas e falta de energia a preservam. Vitória e derrota são desenhadas depois de `verificar_fim`, sem redesenho posterior que apague o resultado.

O redesenho completo remove a representação anterior do robô. A célula limpa é lida da própria matriz, sem manter um segundo mapa. Na base, a cor verde permanece ao redor do quadrado vermelho. A rotina não grava `R` na matriz e não altera bateria ou contadores.

As coordenadas passadas ao preenchimento são unidades do bitmap, não pixels físicos. A cor em `$t9` é uma convenção interna documentada entre as quatro rotinas. O preenchimento não faz recorte de retângulos fora da tela; todas as chamadas atuais ficam dentro das 64×32 unidades, com bateria entre 0 e 30 e contadores válidos. Os cálculos dependem dessa configuração e do mapa 6×6. O HUD consulta as variáveis existentes por `lw`, sem criar cópias persistentes nem gravar nelas.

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

`exibir_mapa_grafico` chama `preencher_ret` e `desenhar_hud` por `jal`. Para preservar seu endereço de retorno e os registradores usados nos laços, reserva 24 bytes: `$s4` em 0, `$s3` em 4, `$s2` em 8, `$s1` em 12, `$s0` em 16 e `$ra` em 20. Ao terminar, restaura os seis valores e libera o quadro. `desenhar_hud` reserva oito bytes, salva `$ra` em 4 e não usa registradores `$s`. Ambos os quadros mantêm o alinhamento de oito bytes durante as chamadas aninhadas. `preencher_ret` utiliza `$t0` a `$t5`, não altera registradores `$s` e retorna por `jr $ra`. O HUD carrega e calcula os valores após as chamadas que poderiam sobrescrever seus temporários.

`desenhar_feedback` também reserva oito bytes e salva `$ra` em 4 antes de chamar `preencher_ret`. Não usa registradores `$s` nem altera `$v0`. Seu argumento em `$a0` é consumido na seleção da cor; depois, `$a0`–`$a3` recebem as dimensões do retângulo. Os pontos de chamada carregam o endereço da mensagem do console após a rotina gráfica, preservando a impressão. Os desvios sobre os resultados de `tentar_mover`, `recarregar_bateria` e `verificar_fim` continuam ocorrendo antes das novas chamadas.

Os conteúdos da disciplina aparecem diretamente na implementação:

- `lw/sw` acessam palavras de estado; `lbu/sb` acessam células de um byte.
- Desvios como `beq`, `bne`, `blez` e formatos estendidos como `bge` implementam decisões, validações e laços.
- `mul`, `mult/mflo`, `addu` e `addiu` calculam endereços e atualizam coordenadas e contadores; `div/mflo` calcula o progresso.
- `li`, `la`, `move` e outros formatos estendidos justificam manter pseudoinstruções habilitadas.

Os serviços utilizados são as syscalls 1 (inteiro), 4 (string), 8 (leitura de string), 10 (encerramento) e 11 (caractere). A leitura textual evita conversão numérica de comandos inválidos. Mensagens em ASCII facilitam sua exibição no console.

## Dimensão do código

A contagem estática foi atualizada em 30/11/2026 na GUI-03, desenvolvida a partir de `086a77b`:

| Categoria de linha | `robo.asm` | `mapa.asm` | Total |
| :--- | ---: | ---: | ---: |
| Instruções, incluindo pseudoinstruções | 434 | 0 | 434 |
| Diretivas | 24 | 17 | 41 |
| Comentários em linhas próprias | 48 | 8 | 56 |
| Linhas vazias | 76 | 3 | 79 |
| Rótulos sem instrução ou diretiva | 65 | 1 | 66 |
| Total físico | 647 | 29 | 676 |

Cada linha de instrução foi contada uma vez, sem contar comentários ao final da linha. Declarações com rótulo e diretiva foram classificadas como diretivas. As contagens anteriores eram 271 no núcleo, 356 na GUI-01 e 400 na GUI-02; a GUI-03 acrescentou 34 linhas de instruções. A contagem não inclui dados, comentários ou preenchimento e não corresponde à quantidade de instruções de máquina após a expansão de pseudoinstruções nem à contagem dinâmica de uma execução.

## Decisões e limitações

O mapa fixo e o controle pelo console mantêm o projeto concentrado em memória e fluxo de controle. O Bitmap Display acrescenta uma visualização das mesmas células, sem mudar os controles. A limpeza automática faz parte da movimentação: não existe comando separado para limpar. A recarga depende de uma solicitação do usuário e não ocorre automaticamente ao chegar à base.

A vitória exige limpeza completa e retorno a (0,0). Fora da base, bateria zero causa derrota mesmo que toda a sujeira já tenha sido removida. Na base, zero de bateria com sujeira restante permite recarregar. A consulta não altera essas regras nem os dados.

Não há navegação automática, previsão de energia para retornar, reinício interno, animações, temporizadores, sons ou textos gráficos. O percurso mínimo para limpar o mapa e voltar à base tem 24 movimentos, verificado por busca exaustiva; a rota foi executada no MARS. A GUI-03 validou o mapa, as barras e os avisos na ferramenta Bitmap Display original em janela no Linux, com execução automatizada do Assembly e capturas do componente. Windows, o percurso manual completo pela IDE e medições de cintilação ou desempenho permanecem pendentes, conforme [docs/testes.md](testes.md).
