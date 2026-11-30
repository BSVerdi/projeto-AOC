# CleanMIPS - Simulador de um Robo Aspirador

# As mensagens usam caracteres ASCII para facilitar a exibicao no console.
.data
boas_vindas: .asciiz "Bem-vindo ao CleanMIPS!\n"
menu:        .asciiz "\nW - Mover para cima\nS - Mover para baixo\nA - Mover para esquerda\nD - Mover para direita\nE - Consultar estado\nR - Recarregar na base\nQ - Sair\nEscolha uma opcao: "
msg_bloqueado: .asciiz "Movimento bloqueado (parede ou borda).\n"
msg_sem_energia: .asciiz "Bateria esgotada. Movimento nao permitido.\n"
msg_recarga: .asciiz "Recarga efetuada. Bateria: 30/30.\n"
msg_fora_base: .asciiz "Recarga permitida apenas na base (0, 0).\n"
msg_status:    .asciiz "Bateria: "
msg_limpas:    .asciiz " | Limpas: "
estado_titulo: .asciiz "\n===== ESTADO DO ROBO =====\nPosicao: ("
estado_virgula: .asciiz ", "
estado_bateria: .asciiz ")\nBateria: "
estado_capacidade: .asciiz "/30\nCelulas limpas: "
estado_barra: .asciiz "/"
estado_restantes: .asciiz "\nSujeiras restantes: "
estado_progresso: .asciiz "\nProgresso: "
estado_fim: .asciiz "%\n==========================\n"
msg_invalida: .asciiz "Entrada invalida. Digite W, A, S, D, E, R ou Q.\n"
msg_saida:   .asciiz "Saida Voluntaria. Encerrando o CleanMIPS.\n"
msg_vitoria: .asciiz "Vitoria! Todas as sujeiras foram limpas e o robo voltou a base.\n"
msg_derrota: .asciiz "Derrota! A bateria esgotou fora da base.\n"
entrada:     .space 64

# Textos do HUD e fonte minima: somente os 26 simbolos usados pelo painel.
hud_bat:     .asciiz "BAT"
hud_lim:     .asciiz "LIM"
hud_maximo:  .asciiz "/30"
hud_pronto:  .asciiz "PRONTO"
hud_travado: .asciiz "TRAVADO"
hud_recarga: .asciiz "RECARGA"
hud_vitoria: .asciiz "VITORIA"
hud_derrota: .asciiz "DERROTA"
fonte_chaves: .asciiz "0123456789/ABCDEGILMNOPRTV"
# Cinco bytes por caractere, um por linha. Bits 2, 1 e 0: esquerda para direita.
# Exemplo: a linha 7 (111 em binario) acende as tres unidades do caractere.
fonte_linhas:
    .byte 7, 5, 5, 5, 7        # 0
    .byte 2, 6, 2, 2, 7        # 1
    .byte 7, 1, 7, 4, 7        # 2
    .byte 7, 1, 7, 1, 7        # 3
    .byte 5, 5, 7, 1, 1        # 4
    .byte 7, 4, 7, 1, 7        # 5
    .byte 7, 4, 7, 5, 7        # 6
    .byte 7, 1, 2, 2, 2        # 7
    .byte 7, 5, 7, 5, 7        # 8
    .byte 7, 5, 7, 1, 7        # 9
    .byte 1, 1, 2, 4, 4        # /
    .byte 2, 5, 7, 5, 5        # A
    .byte 6, 5, 6, 5, 6        # B
    .byte 7, 4, 4, 4, 7        # C
    .byte 6, 5, 5, 5, 6        # D
    .byte 7, 4, 6, 4, 7        # E
    .byte 7, 4, 5, 5, 7        # G
    .byte 7, 2, 2, 2, 7        # I
    .byte 4, 4, 4, 4, 7        # L
    .byte 5, 7, 7, 5, 5        # M
    .byte 5, 7, 7, 7, 5        # N
    .byte 7, 5, 5, 5, 7        # O
    .byte 7, 5, 7, 4, 4        # P
    .byte 6, 5, 6, 5, 5        # R
    .byte 7, 2, 2, 2, 2        # T
    .byte 5, 5, 5, 5, 2        # V

.text
.globl main
main:
    # O MARS inicia a pilha em 0x7fffeffc; alinha para baixo antes das chamadas.
    li $t0, -8
    and $sp, $sp, $t0

    li $v0, 4                   # Syscall 4: imprimir string em $a0.
    la $a0, boas_vindas
    syscall

    jal mostrar_mapa
    jal exibir_mapa_grafico

loop_menu: # Menu Interativo para o console do MARS.
    li $v0, 4
    la $a0, menu
    syscall

    # main termina por syscall 10; nao precisamos retornar ao seu chamador.
    jal ler_comando
    beq $v0, 'Q', sair
    beq $v0, 'q', sair
    beq $v0, 'W', comando_cima
    beq $v0, 'w', comando_cima
    beq $v0, 'S', comando_baixo
    beq $v0, 's', comando_baixo
    beq $v0, 'A', comando_esquerda
    beq $v0, 'a', comando_esquerda
    beq $v0, 'D', comando_direita
    beq $v0, 'd', comando_direita
    beq $v0, 'E', comando_estado
    beq $v0, 'e', comando_estado
    beq $v0, 'R', comando_recarga
    beq $v0, 'r', comando_recarga

    la $a0, msg_invalida
    j exibir_resposta

comando_cima:
    li    $a0, 0
    j     chama_mover

comando_baixo:
    li    $a0, 2
    j     chama_mover

comando_esquerda:
    li    $a0, 1
    j     chama_mover

comando_direita:
    li    $a0, 3
    j     chama_mover

chama_mover:
    jal   tentar_mover
    bltz  $v0, move_sem_energia
    beq   $v0, $zero, move_bloqueado
    j     status_mov

move_bloqueado:
    li    $a0, 1
    jal   desenhar_feedback
    la    $a0, msg_bloqueado
    li    $v0, 4
    syscall
    j     loop_menu

move_sem_energia:
    la $a0, msg_sem_energia
    j exibir_resposta

status_mov:
    la    $a0, msg_status
    li    $v0, 4
    syscall

    lw    $a0, bateria
    li    $v0, 1
    syscall

    la    $a0, msg_limpas
    li    $v0, 4
    syscall

    lw    $a0, limpas
    li    $v0, 1
    syscall

    li    $a0, 10
    li    $v0, 11
    syscall

    jal   mostrar_mapa          # re-renderiza com a celula limpa e o R novo
    jal   exibir_mapa_grafico
    jal   verificar_fim
    beq   $v0, 1, vitoria
    beq   $v0, 2, derrota
    j     loop_menu

comando_estado:
    jal mostrar_estado
    j loop_menu

comando_recarga:
    jal recarregar_bateria
    la $a0, msg_fora_base
    beqz $v0, exibir_resposta
    jal desenhar_hud            # A recarga muda a barra, mas nao muda o mapa.
    li $a0, 2
    jal desenhar_feedback
    la $a0, msg_recarga
    j exibir_resposta

exibir_resposta:
    li $v0, 4
    syscall
    j loop_menu

sair:
    la $a0, msg_saida
    j finalizar

vitoria:
    li $a0, 3
    jal desenhar_feedback       # O mapa e as barras ja mostram os valores finais.
    la $a0, msg_vitoria
    j finalizar

derrota:
    li $a0, 4
    jal desenhar_feedback
    la $a0, msg_derrota

# Os tres encerramentos usam o mesmo relatorio e nao retornam ao menu.
finalizar:
    li $v0, 4
    syscall
    jal mostrar_estado
    li $v0, 10                  # Syscall 10: encerrar o programa.
    syscall

# Retorna 0: em andamento, 1: vitoria, 2: derrota. Apenas consulta a memoria.
# Usa temporarios e nao chama outros procedimentos, preservando $ra.
verificar_fim:
    li $v0, 0
    lw $t0, robo_linha
    lw $t1, robo_coluna
    or $t0, $t0, $t1            # Ambos zero significa que o robo esta na base.
    bnez $t0, verificar_fora_base
    lw $t0, sujeirasRestantes
    bnez $t0, fim_verificacao   # Na base com sujeira: pode continuar e recarregar.
    li $v0, 1
    jr $ra

verificar_fora_base:
    lw $t0, bateria
    bnez $t0, fim_verificacao   # Fora da base, precisa de energia para continuar.
    li $v0, 2
fim_verificacao:
    jr $ra

# Recarrega somente na posicao da base (0,0).
# Retorna 1 se recarregou ou 0 se esta fora da base; altera apenas bateria.
# Nao chama outros procedimentos e usa apenas $t0 como temporario.
recarregar_bateria:
    li $v0, 0
    lw $t0, robo_linha
    bnez $t0, fim_recarga
    lw $t0, robo_coluna
    bnez $t0, fim_recarga
    li $t0, 30                  # Restaura a capacidade; nao soma energia.
    sw $t0, bateria
    li $v0, 1
fim_recarga:
    jr $ra

# Consulta somente de leitura: usa os dados atuais da simulacao.
# Usa $t0-$t2 como temporarios e nao chama outros procedimentos;
# por isso nao precisa salvar $ra nem usar a pilha.
mostrar_estado:
    lw $t0, limpas
    lw $t1, sujeirasRestantes
    addu $t1, $t0, $t1          # Total = limpas + sujeiras restantes.
    li $t2, 100                 # Sem sujeira no total, a limpeza esta completa.
    beqz $t1, estado_exibir
    mul $t2, $t0, 100
    div $t2, $t1
    mflo $t2                   # Percentual inteiro, sem arredondamento.

estado_exibir:
    li $v0, 4
    la $a0, estado_titulo
    syscall
    li $v0, 1
    lw $a0, robo_linha
    syscall
    li $v0, 4
    la $a0, estado_virgula
    syscall
    li $v0, 1
    lw $a0, robo_coluna
    syscall
    li $v0, 4
    la $a0, estado_bateria
    syscall
    li $v0, 1
    lw $a0, bateria
    syscall
    li $v0, 4
    la $a0, estado_capacidade   # Capacidade inicial definida no projeto: 30.
    syscall
    li $v0, 1
    move $a0, $t0
    syscall
    li $v0, 4
    la $a0, estado_barra
    syscall
    li $v0, 1
    move $a0, $t1
    syscall
    li $v0, 4
    la $a0, estado_restantes
    syscall
    li $v0, 1
    lw $a0, sujeirasRestantes
    syscall
    li $v0, 4
    la $a0, estado_progresso
    syscall
    li $v0, 1
    move $a0, $t2
    syscall
    li $v0, 4
    la $a0, estado_fim
    syscall
    jr $ra

# Exibe a matriz sem modificar suas celulas.
# Nao recebe parametros nem retorna valores; usa apenas registradores temporarios.
# Como nao chama outros procedimentos, nao precisa salvar $ra.
mostrar_mapa:
    la $t0, mapa
    lw $t1, mapa_linhas
    lw $t2, mapa_colunas
    lw $t6, robo_linha
    lw $t7, robo_coluna
    li $t3, 0                   # Linha atual, com indices a partir de zero.

loop_linhas:
    bge $t3, $t1, fim_mapa
    li $t4, 0                   # Reinicia a coluna a cada linha.

loop_colunas:
    bge $t4, $t2, fim_linha
    mul $t5, $t3, $t2           # Deslocamento = linha * colunas + coluna.
    addu $t5, $t5, $t4
    addu $t5, $t0, $t5          # Endereco da celula = base + deslocamento.
    lbu $a0, 0($t5)
    bne $t3, $t6, imprimir_celula
    bne $t4, $t7, imprimir_celula
    li $a0, 'R'                 # Mostra o robo sem sobrescrever a celula na memoria.

imprimir_celula:
    li $v0, 11                  # Syscall 11: imprimir um caractere.
    syscall
    addiu $t4, $t4, 1
    j loop_colunas

fim_linha:
    li $a0, 10                  # Quebra de linha depois das seis colunas.
    li $v0, 11
    syscall
    addiu $t3, $t3, 1
    j loop_linhas

fim_mapa:
    jr $ra

# Le uma linha como texto, evitando excecoes de conversao numerica.
# Retorna em $v0 um unico caractere, ou -1 se o formato for invalido.
# O loop do menu verifica se o caractere corresponde a um comando.
# Aceita exatamente um caractere, sem espacos adicionais.
ler_comando:
    li $v0, 8                   # Syscall 8: ler string com limite de tamanho.
    la $a0, entrada
    li $a1, 64                  # Inclui espaco para o terminador nulo.
    syscall

    la $t0, entrada
    lbu $t1, 0($t0)
    beq $t1, 10, entrada_invalida # Linha vazia.
    beqz $t1, entrada_invalida
    lbu $t0, 1($t0)
    beq $t0, 10, entrada_valida  # LF: fim da linha digitada.
    beqz $t0, entrada_valida     # NUL: fim da string.

entrada_invalida:
    li $v0, -1
    jr $ra

entrada_valida:
    move $v0, $t1
    jr $ra

# tenta_mover: $a0 = direcao (0=cima, 1=esquerda, 2=baixo, 3=direita)
# Retorna $v0 = 1 se moveu, 0 se bloqueado (parede ou borda), -1 sem energia.
# Movimento valido: atualiza robo_linha/robo_coluna, gasta 1 bateria e
# limpa a celula ocupada (se havia sujeira). Bloqueado: nao altera nada
tentar_mover:
    addiu $sp, $sp, -16         # 12 bytes de registradores + 4 de alinhamento.
    sw    $ra, 8($sp)
    sw    $s0, 4($sp)
    sw    $s1, 0($sp)

    li    $v0, -1
    lw    $t7, bateria
    blez  $t7, fim_mover        # Sem energia, retorna antes de alterar o estado.

    lw    $s0, robo_linha        # $s0 = linha atual
    lw    $s1, robo_coluna       # $s1 = coluna atual
    lw    $t1, mapa_linhas       # $t1 = N linhas
    lw    $t2, mapa_colunas      # $t2 = N colunas

    li    $v0, 0                 # padrao: bloqueado
    beq   $a0, $zero, dir_cima
    li    $t3, 1
    beq   $a0, $t3, dir_esq
    li    $t3, 2
    beq   $a0, $t3, dir_baixo
    li    $t3, 3
    beq   $a0, $t3, dir_dir
    j     fim_mover              # direcao invalida

dir_cima:
    slti  $t4, $s0, 1           # 1 se na borda de cima (linha == 0)
    beq   $t4, $zero, sobe
    j     fim_mover
sobe:
    addiu $s0, $s0, -1
    j     valida_destino

dir_esq:
    slti  $t4, $s1, 1           # 1 se na borda esquerda (coluna == 0)
    beq   $t4, $zero, anda
    j     fim_mover
anda:
    addiu $s1, $s1, -1
    j     valida_destino

dir_baixo:
    addiu $t4, $t1, -1          # $t4 = N-1
    slt   $t5, $s0, $t4         # 1 se linha < N-1 (pode descer)
    beq   $t5, $zero, fim_mover
    addiu $s0, $s0, 1
    j     valida_destino

dir_dir:
    addiu $t4, $t2, -1          # $t4 = N-1
    slt   $t5, $s1, $t4         # 1 se coluna < N-1 (pode ir a direita)
    beq   $t5, $zero, fim_mover
    addiu $s1, $s1, 1
    j     valida_destino

valida_destino:
    mult  $s0, $t2              # $lo = linha * colunas
    mflo  $t4                   # $t4 = deslocamento da linha
    addu  $t4, $t4, $s1         # $t4 = indice da celula
    la    $t5, mapa
    addu  $t5, $t5, $t4         # $t5 = endereco da celula
    lbu   $t6, 0($t5)           # $t6 = caractere do destino
    li    $t7, '#'
    beq   $t6, $t7, fim_mover   # parede: bloqueado

    # ---- movimento valido ----
    li    $v0, 1
    sw    $s0, robo_linha
    sw    $s1, robo_coluna

    # gasta 1 bateria
    lw    $t7, bateria
    addiu $t7, $t7, -1
    sw    $t7, bateria

    # limpa a celula se havia sujeira
    li    $t7, '*'
    bne   $t6, $t7, fim_mover
    li    $t7, '.'
    sb    $t7, 0($t5)           # marca a celula como limpa
    lw    $t7, sujeirasRestantes
    addiu $t7, $t7, -1
    sw    $t7, sujeirasRestantes
    lw    $t7, limpas
    addiu $t7, $t7, 1
    sw    $t7, limpas
    j     fim_mover

fim_mover:
    lw    $s1, 0($sp)
    lw    $s0, 4($sp)
    lw    $ra, 8($sp)
    addiu $sp, $sp, 16
    jr    $ra

# Bitmap Display do MARS (Tools > Bitmap Display).
# Configuracao necessaria no painel da ferramenta:
#   Unit Width in Pixels:  8        Unit Height in Pixels:  8
#   Display Width:       512        Display Height:       256
#   Base address for display: 0x10008000 ($gp)
# Resultado: tela de 64x32 unidades, com mapa a esquerda e painel a direita.
 
# preencher_ret: preenche um retangulo no bitmap.
# $a0 = x, $a1 = y, $a2 = largura, $a3 = altura (em unidades), $t9 = cor.
preencher_ret:
    li    $t0, 0x10008000       # base do display
    move  $t1, $a1              # y atual
    addu  $t2, $a1, $a3         # y final
pr_y:
    bge   $t1, $t2, pr_fim
    move  $t3, $a0              # x atual
    addu  $t4, $a0, $a2         # x final
pr_x:
    bge   $t3, $t4, pr_prox_y
    sll   $t5, $t1, 6           # y * 64
    addu  $t5, $t5, $t3         # + x
    sll   $t5, $t5, 2           # * 4 bytes por unidade
    addu  $t5, $t5, $t0         # endereco do pixel
    sw    $t9, 0($t5)
    addiu $t3, $t3, 1
    j     pr_x
pr_prox_y:
    addiu $t1, $t1, 1
    j     pr_y
pr_fim:
    jr    $ra
 
# exibir_mapa_grafico: redesenha o mapa e o painel no Bitmap Display.
# Cores: '.' cinza claro, '#' cinza escuro, '*' laranja, 'B' verde.
# O robo e um quadrado vermelho 2x2 centralizado na celula que ocupa.
exibir_mapa_grafico:
    addiu $sp, $sp, -24
    sw    $ra, 20($sp)
    sw    $s0, 16($sp)
    sw    $s1, 12($sp)
    sw    $s2, 8($sp)
    sw    $s3, 4($sp)
    sw    $s4, 0($sp)
 
    # O fundo tambem limpa o aviso anterior na inicializacao e ao mover.
    li    $a0, 0
    li    $a1, 0
    li    $a2, 64
    li    $a3, 32
    li    $t9, 0x00000000
    jal   preencher_ret
 
    la    $s0, mapa             # $s0 = base do mapa
    lw    $s1, mapa_linhas      # $s1 = N linhas
    lw    $s2, mapa_colunas     # $s2 = N colunas
    li    $s3, 0                # $s3 = linha i
gl_linhas:
    bge   $s3, $s1, gl_robo
    li    $s4, 0                # $s4 = coluna j
gl_colunas:
    bge   $s4, $s2, gl_prox_linha
 
    mul   $t0, $s3, $s2         # indice = i * colunas + j
    addu  $t0, $t0, $s4
    addu  $t0, $s0, $t0
    lbu   $t1, 0($t0)           # conteudo da celula
 
    mul   $a0, $s4, 5           # x = 1 + j*5
    addiu $a0, $a0, 1
    mul   $a1, $s3, 5           # y = 1 + i*5
    addiu $a1, $a1, 1
    li    $a2, 4
    li    $a3, 4
 
    li    $t9, 0x00F0F0F0       # padrao: celula livre
    li    $t2, '#'
    beq   $t1, $t2, gl_parede
    li    $t2, '*'
    beq   $t1, $t2, gl_sujeira
    li    $t2, 'B'
    beq   $t1, $t2, gl_base
    j     gl_desenha
gl_parede:
    li    $t9, 0x00404040
    j     gl_desenha
gl_sujeira:
    li    $t9, 0x00FFA500
    j     gl_desenha
gl_base:
    li    $t9, 0x0050C850
gl_desenha:
    jal   preencher_ret
    addiu $s4, $s4, 1
    j     gl_colunas
 
gl_prox_linha:
    addiu $s3, $s3, 1
    j     gl_linhas
 
gl_robo:
    lw    $t0, robo_linha
    lw    $t1, robo_coluna
    mul   $a0, $t1, 5           # x = 1 + coluna*5 + 1
    addiu $a0, $a0, 2
    mul   $a1, $t0, 5           # y = 1 + linha*5 + 1
    addiu $a1, $a1, 2
    li    $a2, 2
    li    $a3, 2
    li    $t9, 0x00DC3232
    jal   preencher_ret
    jal   desenhar_hud          # Desenha depois do fundo para nao apagar as barras.
    li    $a0, 0
    jal   desenhar_feedback     # Todo redesenho completo volta ao estado PRONTO.
 
    lw    $s4, 0($sp)
    lw    $s3, 4($sp)
    lw    $s2, 8($sp)
    lw    $s1, 12($sp)
    lw    $s0, 16($sp)
    lw    $ra, 20($sp)
    addiu $sp, $sp, 24
    jr    $ra

# desenhar_hud: consulta o estado sem alterar as variaveis da simulacao.
# Bateria: 1 unidade grafica por energia; progresso azul: 24 unidades no total.
# Usa temporarios apenas entre chamadas e salva $ra em um quadro alinhado.
desenhar_hud:
    addiu $sp, $sp, -8
    sw    $ra, 4($sp)

    # Divisoria entre o mapa e o painel.
    li    $a0, 31
    li    $a1, 1
    li    $a2, 1
    li    $a3, 29
    li    $t9, 0x00404040
    jal   preencher_ret

    # Refaz o fundo de cada barra antes de preencher seu valor atual.
    li    $a0, 33
    li    $a1, 8
    li    $a2, 30
    li    $a3, 4
    li    $t9, 0x00404040
    jal   preencher_ret

    li    $a0, 33
    li    $a1, 27
    li    $a2, 24
    li    $a3, 4
    li    $t9, 0x00404040
    jal   preencher_ret

    li    $a0, 33
    li    $a1, 8
    lw    $a2, bateria
    li    $a3, 4
    li    $t9, 0x0050C850
    blez  $a2, hud_bateria
    bgt   $a2, 5, hud_bateria
    li    $t9, 0x00FFC107       # De 1 a 5: aviso visual, sem alterar as regras.
hud_bateria:
    jal   preencher_ret

    # Com oito sujeiras, cada limpeza preenche tres unidades da barra azul.
    lw    $t0, limpas
    lw    $t1, sujeirasRestantes
    addu  $t1, $t0, $t1
    li    $a2, 24               # Sem sujeiras no total, a limpeza esta completa.
    beqz  $t1, hud_progresso
    mul   $t0, $t0, 24
    div   $t0, $t1
    mflo  $a2
hud_progresso:
    li    $a0, 33
    li    $a1, 27
    li    $a3, 4
    li    $t9, 0x000096DC
    jal   preencher_ret

    # Limpa os dois cabecalhos, incluindo o espaco de uma dezena que desapareceu.
    li    $a0, 33
    li    $a1, 1
    li    $a2, 31
    li    $a3, 5
    li    $t9, 0
    jal   preencher_ret
    li    $a0, 33
    li    $a1, 21
    li    $a2, 31
    li    $a3, 5
    jal   preencher_ret

    li    $a0, 33
    li    $a1, 1
    la    $a2, hud_bat
    li    $t9, 0x00FFFFFF
    jal   desenhar_texto
    li    $a0, 51               # Bateria alinhada antes do separador em x=53.
    li    $a1, 1
    lw    $a2, bateria
    jal   desenhar_numero
    li    $a0, 53
    li    $a1, 1
    la    $a2, hud_maximo
    jal   desenhar_texto

    li    $a0, 33
    li    $a1, 21
    la    $a2, hud_lim
    jal   desenhar_texto
    li    $a0, 55
    li    $a1, 21
    lw    $a2, limpas
    jal   desenhar_numero
    li    $a0, 57
    li    $a1, 21
    li    $a2, '/'
    jal   desenhar_caractere
    li    $a0, 63
    li    $a1, 21
    lw    $a2, limpas
    lw    $t0, sujeirasRestantes
    addu  $a2, $a2, $t0         # O mapa atual tem oito sujeiras no total.
    jal   desenhar_numero

    lw    $ra, 4($sp)
    addiu $sp, $sp, 8
    jr    $ra

# desenhar_feedback: $a0 = 0 neutro, 1 bloqueio, 2 recarga, 3 vitoria, 4 derrota.
# Desenha texto e fundo entre as barras; nao altera o estado nem $v0.
# Salva $ra e os registradores $s usados para manter texto, posicao e cor.
desenhar_feedback:
    addiu $sp, $sp, -16
    sw    $ra, 12($sp)
    sw    $s0, 8($sp)
    sw    $s1, 4($sp)
    sw    $s2, 0($sp)

    la    $s0, hud_pronto
    li    $s1, 36               # Seis letras: largura 23, centralizada na caixa.
    li    $s2, 0x00FFFFFF
    li    $t9, 0x00000000       # Neutro ou codigo desconhecido: fundo preto.
    beq   $a0, 1, feedback_bloqueio
    beq   $a0, 2, feedback_recarga
    beq   $a0, 3, feedback_vitoria
    beq   $a0, 4, feedback_derrota
    j     feedback_caixa
feedback_bloqueio:
    la    $s0, hud_travado
    li    $t9, 0x00FFA500
    j     feedback_claro
feedback_recarga:
    la    $s0, hud_recarga
    li    $t9, 0x0000C8B4
    j     feedback_claro
feedback_vitoria:
    la    $s0, hud_vitoria
    li    $t9, 0x0050C850
    j     feedback_claro
feedback_derrota:
    la    $s0, hud_derrota
    li    $t9, 0x00DC3232
    li    $s1, 34
    j     feedback_caixa
feedback_claro:
    # Sete letras ocupam 27 unidades. Nos fundos claros, usa texto preto.
    li    $s1, 34
    li    $s2, 0
feedback_caixa:
    li    $a0, 33
    li    $a1, 13
    li    $a2, 30
    li    $a3, 7
    jal   preencher_ret

    move  $a0, $s1
    li    $a1, 14
    move  $a2, $s0
    move  $t9, $s2
    jal   desenhar_texto

    lw    $s2, 0($sp)
    lw    $s1, 4($sp)
    lw    $s0, 8($sp)
    lw    $ra, 12($sp)
    addiu $sp, $sp, 16
    jr    $ra

# desenhar_caractere: $a0=x, $a1=y, $a2=ASCII, $t9=cor. Desenha somente os bits 1.
# O chamador prepara o fundo. Simbolos ausentes da fonte nao desenham nada.
# preencher_ret preserva $t9; os valores que precisam sobreviver ficam em $s.
desenhar_caractere:
    addiu $sp, $sp, -32
    sw    $ra, 24($sp)
    sw    $s0, 20($sp)
    sw    $s1, 16($sp)
    sw    $s2, 12($sp)
    sw    $s3, 8($sp)
    sw    $s4, 4($sp)
    sw    $s5, 0($sp)
    move  $s0, $a0
    move  $s1, $a1
    la    $t0, fonte_chaves
    li    $t1, 0
car_busca:
    lbu   $t2, 0($t0)
    beqz  $t2, car_fim
    beq   $t2, $a2, car_encontrado
    addiu $t0, $t0, 1
    addiu $t1, $t1, 1
    j     car_busca
car_encontrado:
    mul   $t1, $t1, 5
    la    $s2, fonte_linhas
    addu  $s2, $s2, $t1
    li    $s3, 5
car_linha:
    lbu   $s5, 0($s2)
    li    $s4, 0
car_coluna:
    li    $t0, 4                # Mascara 100, depois 010 e 001.
    srlv  $t0, $t0, $s4
    and   $t0, $t0, $s5
    beqz  $t0, car_proxima_coluna
    addu  $a0, $s0, $s4
    move  $a1, $s1
    li    $a2, 1
    li    $a3, 1
    jal   preencher_ret
car_proxima_coluna:
    addiu $s4, $s4, 1
    blt   $s4, 3, car_coluna
    addiu $s2, $s2, 1
    addiu $s1, $s1, 1
    addiu $s3, $s3, -1
    bnez  $s3, car_linha
car_fim:
    lw    $s5, 0($sp)
    lw    $s4, 4($sp)
    lw    $s3, 8($sp)
    lw    $s2, 12($sp)
    lw    $s1, 16($sp)
    lw    $s0, 20($sp)
    lw    $ra, 24($sp)
    addiu $sp, $sp, 32
    jr    $ra

# desenhar_texto: $a0=x, $a1=y, $a2=string terminada em NUL, $t9=cor.
# Avanca quatro unidades: tres do caractere e uma de separacao.
desenhar_texto:
    addiu $sp, $sp, -16
    sw    $ra, 12($sp)
    sw    $s0, 8($sp)
    sw    $s1, 4($sp)
    sw    $s2, 0($sp)
    move  $s0, $a0
    move  $s1, $a1
    move  $s2, $a2
texto_proximo:
    lbu   $a2, 0($s2)
    beqz  $a2, texto_fim
    move  $a0, $s0
    move  $a1, $s1
    jal   desenhar_caractere
    addiu $s0, $s0, 4
    addiu $s2, $s2, 1
    j     texto_proximo
texto_fim:
    lw    $s2, 0($sp)
    lw    $s1, 4($sp)
    lw    $s0, 8($sp)
    lw    $ra, 12($sp)
    addiu $sp, $sp, 16
    jr    $ra

# desenhar_numero: $a0=x da borda direita, $a1=y, $a2=valor de 0 a 99, $t9=cor.
# O HUD usa 0..30 e 0..8. Nao imprime zero a esquerda nem altera o valor original.
desenhar_numero:
    addiu $sp, $sp, -16
    sw    $ra, 12($sp)
    sw    $s0, 8($sp)
    sw    $s1, 4($sp)
    sw    $s2, 0($sp)
    move  $s0, $a0
    move  $s1, $a1
    li    $t0, 10
    div   $a2, $t0
    mflo  $s2                  # Guarda a dezena antes da chamada aninhada.
    mfhi  $t1
    addiu $a2, $t1, '0'
    addiu $a0, $s0, -2
    jal   desenhar_caractere
    beqz  $s2, numero_fim
    addiu $a0, $s0, -6
    move  $a1, $s1
    addiu $a2, $s2, '0'
    jal   desenhar_caractere
numero_fim:
    lw    $s2, 0($sp)
    lw    $s1, 4($sp)
    lw    $s0, 8($sp)
    lw    $ra, 12($sp)
    addiu $sp, $sp, 16
    jr    $ra
