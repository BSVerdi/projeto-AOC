# Ficha técnica — CleanMIPS

## Identificação

O CleanMIPS é um simulador interativo de robô aspirador desenvolvido em Assembly MIPS por Luiz Moloni e Breno Silveira, para a disciplina Arquitetura e Organização de Computadores da UNIFESP — ICT, sob orientação da Prof.ª Denise Stringhini. A execução utiliza o MARS 4.5, com pseudoinstruções habilitadas e delayed branching desabilitado.

O objetivo é aplicar decisões, laços, procedimentos e acesso à memória em uma simulação controlada pelo usuário. O robô percorre um mapa fixo, limpa sujeiras automaticamente e utiliza uma bateria recarregável. Para vencer, precisa limpar o ambiente e retornar à estação.

## Organização e fluxo de execução

O programa está dividido em dois arquivos. `src/mapa.asm` declara a matriz, as dimensões, as coordenadas, a bateria e os contadores. `src/robo.asm` contém mensagens, buffer de entrada, fluxo principal e os seis procedimentos da simulação. A diretiva `.globl` permite compartilhar os dados entre os arquivos, que precisam ser montados conjuntamente.

Em `main`, a pilha é alinhada a 8 bytes, as boas-vindas são impressas e o mapa é exibido. O laço principal apresenta o menu, chama `ler_comando` e seleciona a operação. Depois de um movimento válido, o programa mostra bateria e contador de limpeza, atualiza a exibição do mapa e chama `verificar_fim`. Se a missão continuar, retorna ao menu.

Consultas e recargas também retornam ao menu. Vitória, derrota e saída voluntária convergem para o rótulo `finalizar`, que apresenta a mensagem correspondente, chama `mostrar_estado` e encerra pela syscall 10. `finalizar` é um trecho de controle sem retorno, não um sétimo procedimento. O mesmo vale para rótulos auxiliares como `loop_menu`, `status_mov` e `valida_destino`.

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

O total de sujeiras usado na consulta é `limpas + sujeirasRestantes`. O percentual é calculado por `(limpas × 100) / total`, com divisão inteira e descarte da parte fracionária. Assim, uma célula limpa de oito corresponde a 12%. Se o total for zero, o procedimento apresenta 100% sem executar divisão.

## Registradores, pilha e entrada/saída

`$a0` transmite a direção para `tentar_mover` e os argumentos de impressão das syscalls. `$v0` seleciona os serviços e transporta os retornos dos procedimentos. Os registradores `$t` armazenam valores temporários; o chamador não depende de sua preservação. `jal` guarda o endereço de retorno em `$ra`, e `jr $ra` retoma a execução.

Os seis procedimentos não fazem chamadas aninhadas por `jal`. Os que usam apenas temporários não precisam criar um quadro de pilha. `tentar_mover` usa `$s0` e `$s1` para as coordenadas e mantém o salvamento existente de `$ra`. Seu quadro ocupa 16 bytes:

| Deslocamento a partir de `$sp` | Conteúdo |
| :---: | :--- |
| 0 | Valor anterior de `$s1` |
| 4 | Valor anterior de `$s0` |
| 8 | Endereço de retorno em `$ra` |
| 12 | Espaço de alinhamento |

Todos os caminhos de saída de `tentar_mover` passam por `fim_mover`, que restaura os registradores e libera os 16 bytes. O alinhamento inicial em `main` e o tamanho do quadro mantêm `$sp` múltiplo de 8. Como `main` e a finalização encerram por syscall 10, não precisam retornar a um chamador.

Os conteúdos da disciplina aparecem diretamente na implementação:

- `lw/sw` acessam palavras de estado; `lbu/sb` acessam células de um byte.
- Desvios como `beq`, `bne`, `blez` e formatos estendidos como `bge` implementam decisões, validações e laços.
- `mul`, `mult/mflo`, `addu` e `addiu` calculam endereços e atualizam coordenadas e contadores; `div/mflo` calcula o progresso.
- `li`, `la`, `move` e outros formatos estendidos justificam manter pseudoinstruções habilitadas.

Os serviços utilizados são as syscalls 1 (inteiro), 4 (string), 8 (leitura de string), 10 (encerramento) e 11 (caractere). A leitura textual evita conversão numérica de comandos inválidos. Mensagens em ASCII facilitam sua exibição no console.

## Dimensão do código

A contagem estática foi conferida em 30/11/2026, sobre os arquivos do commit `e4f5362`:

| Categoria de linha | `robo.asm` | `mapa.asm` | Total |
| :--- | ---: | ---: | ---: |
| Instruções, incluindo pseudoinstruções | 271 | 0 | 271 |
| Diretivas | 24 | 17 | 41 |
| Comentários em linhas próprias | 27 | 8 | 35 |
| Linhas vazias | 55 | 3 | 58 |
| Rótulos sem instrução ou diretiva | 42 | 1 | 43 |
| Total físico | 419 | 29 | 448 |

Cada linha de instrução foi contada uma vez, sem contar comentários ao final da linha. Declarações com rótulo e diretiva foram classificadas como diretivas. A contagem de 271 linhas úteis supera o mínimo de 100 sem incluir dados, comentários ou preenchimento. Ela não corresponde à quantidade de instruções de máquina após a expansão de pseudoinstruções nem à contagem dinâmica de uma execução.

## Decisões e limitações

O mapa fixo e a representação textual mantêm o projeto concentrado em memória e fluxo de controle. A limpeza automática faz parte da movimentação: não existe comando separado para limpar. A recarga depende de uma solicitação do usuário e não ocorre automaticamente ao chegar à base.

A vitória exige limpeza completa e retorno a (0,0). Fora da base, bateria zero causa derrota mesmo que toda a sujeira já tenha sido removida. Na base, zero de bateria com sujeira restante permite recarregar. A consulta não altera essas regras nem os dados.

Não há navegação automática, previsão de energia para retornar, reinício interno ou interface gráfica própria. O percurso mínimo para limpar o mapa e voltar à base tem 24 movimentos, verificado por busca exaustiva; a rota foi executada no MARS. As execuções documentadas ocorreram por terminal no Linux. Windows e a interface gráfica permanecem sem validação prática, conforme [docs/testes.md](testes.md).
