# CleanMIPS — Robô Aspirador

O CleanMIPS é um simulador de robô aspirador em Assembly MIPS, executado no MARS 4.5. O usuário controla o robô em um ambiente 6×6, desviando de obstáculos e administrando a bateria. Durante o percurso, o robô limpa automaticamente as células com sujeira. O objetivo é concluir a limpeza e retornar à estação de recarga.

O projeto foi desenvolvido por **Luiz Moloni e Breno Silveira** para a disciplina **Arquitetura e Organização de Computadores**, da **UNIFESP — ICT**, sob orientação da **Prof.ª Denise Stringhini**, no contexto do CRIATHON MIPS.

## Funcionamento

O simulador oferece movimentação manual com verificação de paredes e limites, limpeza automática, bateria, recarga na estação e consulta de estado. Os comandos são lidos como texto; entradas vazias, espaços adicionais e múltiplos caracteres são rejeitados. Letras maiúsculas e minúsculas são aceitas.

O ambiente também pode ser acompanhado no Bitmap Display do MARS, com um painel lateral de bateria, progresso da limpeza e avisos de eventos. A visualização gráfica é opcional: o mapa textual e os comandos continuam disponíveis pelo console.

Cada movimento válido consome uma unidade de bateria, mesmo ao revisitar uma célula limpa. Entrar em uma célula com sujeira substitui `*` por `.`, incrementa o contador de limpas e decrementa o de sujeiras restantes. Revisitar a mesma célula não aumenta novamente o contador. Movimentos bloqueados não alteram o estado.

A bateria começa com 30 unidades. A recarga é manual, permitida somente em (0,0), e restaura exatamente 30 unidades. Na base, bateria zero ainda permite consultar, recarregar ou sair enquanto houver sujeira.

A missão termina por:

- **Vitória:** todas as sujeiras foram removidas e o robô retornou à base, inclusive se chegar com bateria zero.
- **Derrota:** a bateria chega a zero fora da base, imediatamente após o movimento que consumiu a última unidade.
- **Saída voluntária:** o usuário informa `Q`, independentemente do progresso.

Limpar a última sujeira fora da base não encerra a missão: ainda é necessário voltar. Todos os encerramentos apresentam os indicadores finais.

## Ambiente e comandos

O mapa inicial armazenado em `src/mapa.asm` é:

```text
B.*.#.
.#.*..
*..#.*
.*....
.#*.#.
*...*.
```

| Símbolo | Significado            |
| :-----: | :--------------------- |
|   `.`   | Célula livre           |
|   `#`   | Parede ou obstáculo    |
|   `*`   | Célula com sujeira     |
|   `B`   | Base de recarga        |
|   `R`   | Posição visual do robô |

São 36 células: 22 livres, 5 paredes, 8 sujeiras e 1 base. Linha e coluna começam em zero. O robô inicia em (0,0); suas coordenadas são armazenadas separadamente. Por isso, a primeira linha aparece como `R.*.#.` no console, mas a matriz mantém `B` nessa posição.

Digite um comando e pressione **Enter**:

| Comando | Operação                                        |
| :-----: | :---------------------------------------------- |
|   `W`   | Mover para cima                                 |
|   `A`   | Mover para a esquerda                           |
|   `S`   | Mover para baixo                                |
|   `D`   | Mover para a direita                            |
|   `E`   | Consultar posição, bateria, limpeza e progresso |
|   `R`   | Recarregar na base                              |
|   `Q`   | Encerrar voluntariamente                        |

Após `D`, `D`, `E`, a consulta mostra:

```text
===== ESTADO DO ROBO =====
Posicao: (0, 2)
Bateria: 28/30
Celulas limpas: 1/8
Sujeiras restantes: 7
Progresso: 12%
==========================
```

## Instalação e execução

São necessários Java, Git e o JAR do MARS 4.5. Guarde o simulador em uma pasta permanente, fora do repositório. Os exemplos usam `Tools/MARS` na pasta pessoal; o JAR não precisa ser incluído no Git.

O arquivo usado nos testes está disponível na [release oficial do MARS 4.5](https://github.com/dpetersanderson/MARS/releases/tag/v.4.5.1). Baixe o arquivo `Mars4_5.jar`, não os arquivos ZIP/TAR de código-fonte.

### Linux — Ubuntu 24.04

A execução por terminal foi verificada em Ubuntu 24.04 com OpenJDK 21. Em outras distribuições, adapte a instalação dos pacotes ao gerenciador disponível. Para Ubuntu 24.04, os comandos seguem as orientações de [Java no Ubuntu](https://ubuntu.com/developers/docs/howto/java-setup/) e [Git no Linux](https://git-scm.com/install/linux):

```bash
sudo apt update
sudo apt install openjdk-21-jdk git curl
java -version
git --version
```

Em uma pasta onde deseja manter o projeto, clone o repositório e baixe o simulador:

```bash
git clone https://github.com/BSVerdi/projeto-AOC.git
cd projeto-AOC
mkdir -p "$HOME/Tools/MARS"
curl -fL "https://github.com/dpetersanderson/MARS/releases/download/v.4.5.1/Mars4_5.jar" -o "$HOME/Tools/MARS/Mars4_5.jar"
java -jar "$HOME/Tools/MARS/Mars4_5.jar"
```

Siga a configuração da interface descrita abaixo. Como alternativa, com o terminal na raiz do projeto, execute diretamente:

```bash
java -jar "$HOME/Tools/MARS/Mars4_5.jar" nc me ae1 se2 sm p src/robo.asm
```

### Windows — PowerShell

As instruções foram conferidas com as fontes oficiais, mas não executadas em Windows. Com o WinGet disponível no Windows 10/11, instale Java e Git conforme as orientações da [Microsoft para OpenJDK](https://learn.microsoft.com/en-us/java/openjdk/install) e do [Git para Windows](https://git-scm.com/install/windows):

```powershell
winget install --id Microsoft.OpenJDK.17 -e --source winget
winget install --id Git.Git -e --source winget
```

Se o WinGet não estiver disponível, utilize os instaladores indicados nessas páginas. Reabra o PowerShell após a instalação para atualizar o PATH e verifique:

```powershell
java -version
git --version
```

Em uma pasta onde deseja manter o projeto:

```powershell
git clone https://github.com/BSVerdi/projeto-AOC.git
Set-Location projeto-AOC
New-Item -ItemType Directory -Force -Path "$HOME\Tools\MARS" | Out-Null
Invoke-WebRequest -Uri "https://github.com/dpetersanderson/MARS/releases/download/v.4.5.1/Mars4_5.jar" -OutFile "$HOME\Tools\MARS\Mars4_5.jar"
java -jar "$HOME\Tools\MARS\Mars4_5.jar"
```

Siga a mesma configuração da interface. Para executar pelo PowerShell, na raiz do projeto:

```powershell
java -jar "$HOME\Tools\MARS\Mars4_5.jar" nc me ae1 se2 sm p src/robo.asm
```

### Configuração da interface do MARS

1. Em **File > Open**, abra `src/robo.asm` e mantenha esse arquivo selecionado.
2. Em **Settings**, habilite **Assemble all files in directory** e **Permit extended (pseudo) instructions and formats**.
3. Habilite **Initialize Program Counter to global 'main' if defined** e deixe **Delayed branching** desabilitado. Para digitar no console, desabilite **Popup dialog for input syscalls (5,6,7,8,12)**.
4. Selecione **Run > Assemble** (F3).
5. Ajuste **Run speed** para **at max (no interaction)**. Para acompanhar o mapa gráfico, abra, configure e conecte o Bitmap Display conforme a seção abaixo, antes de executar.
6. Selecione **Run > Go** (F5).
7. Informe os comandos na aba **Run I/O**, pressionando Enter após cada um. Observe o HUD e espere a próxima solicitação antes de enviar outro comando.

Os dois arquivos Assembly devem ser montados juntos: `mapa.asm` declara os símbolos globais usados por `robo.asm`. Erros como símbolo `mapa` ou `bateria` não encontrado indicam que a montagem conjunta deve ser conferida.

Na linha de comando, `p` monta os arquivos do diretório e `sm` inicia em `main`. As demais opções controlam as mensagens do simulador e os códigos de saída, conforme o [manual do MARS](https://dpetersanderson.github.io/Help/MarsHelpCommand.html). As configurações da interface e da linha de comando são independentes.

## Mapa e painel gráfico — Bitmap Display

Depois de montar o programa, abra **Tools > Bitmap Display**. Utilize exatamente estes valores:

| Configuração             | Valor              |
| :----------------------- | :----------------- |
| Unit Width in Pixels     | 8                  |
| Unit Height in Pixels    | 8                  |
| Display Width in Pixels  | 512                |
| Display Height in Pixels | 256                |
| Base address for display | `0x10008000 ($gp)` |

Clique em **Connect to MIPS**; o botão passa a indicar **Disconnect from MIPS**. Só então execute em **Run > Go** e digite os comandos no **Run I/O**. Posicione o Bitmap Display de modo que o console também fique visível. A ferramenta acompanha escritas na memória, por isso precisa estar preparada antes da execução.

Abrir o Bitmap Display enquanto o programa aguarda entrada pode bloquear a interface do MARS. Se ainda não abriu a ferramenta, digite `Q` primeiro; depois abra, configure e conecte o display, use **Run > Reset** e execute novamente com F5. Se a IDE já deixou de responder, reabra o MARS e prepare a ferramenta antes de executar.

O botão **Reset** dentro do Bitmap Display limpa sua imagem; ele não reinicia o robô. Uma consulta `E` não refaz esse desenho, pois é somente de leitura. Para reiniciar um cenário, encerre com `Q`, use **Run > Reset** na janela principal e confira a conexão antes de executar novamente.

Use a velocidade máxima para a apresentação. A indicação **no interaction** refere-se às atualizações por instrução das tabelas internas; o console e o Bitmap Display continuam funcionando. Em velocidades reduzidas, os laços de desenho podem demorar para completar a imagem.

| Elemento                                     | Cor RGB                                   |
| :------------------------------------------- | :---------------------------------------- |
| Célula livre                                 | Cinza claro — `#F0F0F0`                   |
| Parede                                       | Cinza escuro — `#404040`                  |
| Sujeira                                      | Laranja — `#FFA500`                       |
| Base                                         | Verde — `#50C850`                         |
| Robô                                         | Vermelho — `#DC3232`                      |
| Fundo e separação entre células              | Preto — `#000000`                         |
| Bateria acima de 5, barra superior           | Verde — `#50C850`                         |
| Bateria entre 1 e 5, barra superior          | Âmbar — `#FFC107`                         |
| Progresso da limpeza, barra inferior         | Azul — `#0096DC`                          |
| Parte não preenchida das barras e divisória  | Cinza escuro — `#404040`                  |
| `PRONTO`, sem aviso ativo                    | Fundo preto; texto branco                 |
| `TRAVADO`, parede ou borda                   | Fundo laranja — `#FFA500`; texto preto    |
| `RECARGA`, energia restaurada                | Fundo verde-água — `#00C8B4`; texto preto |
| `VITORIA`, limpeza completa e retorno à base | Fundo verde — `#50C850`; texto preto      |
| `DERROTA`, energia esgotada fora da base     | Fundo vermelho — `#DC3232`; texto branco  |

![Mapa e HUD com rótulos, números e estado na ferramenta Bitmap Display do MARS](docs/evidencias/gui-03.5/inicial.png)

O mapa ocupa a esquerda; o painel ocupa a direita, separado por uma linha cinza. No topo, `BAT` identifica a bateria, com o valor atual sobre a capacidade, como `30/30` ou `5/30`. Na parte inferior, `LIM` identifica a limpeza, com valores de `0/8` a `8/8`. A caixa central mostra o estado por uma palavra, sem depender apenas da cor.

A barra de bateria diminui a cada movimento válido e fica âmbar entre 1 e 5 unidades. A barra azul avança a cada nova sujeira removida; revisitar uma célula limpa não aumenta o progresso. O cinza representa a parte não preenchida. Com bateria zero, toda a barra superior fica cinza e o valor mostra `0/30`. A recarga restaura o indicador para `30/30`.

O mapa e o painel aparecem ao iniciar e são atualizados após cada movimento válido. O robô é um quadrado vermelho centralizado na célula, preservando a cor da base ou do piso ao redor. Depois da limpeza, a célula fica cinza claro. A recarga atualiza o painel; os bloqueios alteram apenas a caixa de eventos.

A caixa entre as barras começa em `PRONTO`. Bloqueio por parede ou borda mostra `TRAVADO`; recarga aceita mostra `RECARGA`. O próximo movimento válido volta a `PRONTO`, salvo se encerrar a missão em `VITORIA` ou `DERROTA`. Consultas, entradas inválidas, recargas rejeitadas e tentativas sem energia preservam o último aviso. A falta de energia não gera aviso de colisão. O estado final permanece visível após o encerramento. `Q` mantém a última imagem, sem aviso próprio.

A visualização depende das dimensões e do endereço acima. A fonte é pequena e limitada às letras, dígitos e separador usados pelo painel, sem acentos ou minúsculas. Não há animações, temporizadores, sons ou controles gráficos. Use `E` para consultar também coordenadas, sujeiras restantes e percentual de limpeza. O programa continua funcionando pelo console quando a ferramenta está fechada.

## Organização do código

| Elemento | Responsabilidade |
| :--- | :--- |
| `src/mapa.asm` | Matriz 6×6, dimensões, posição do robô, bateria e contadores de limpeza |
| `src/robo.asm` | Programa principal, menu, interação e procedimentos do simulador |
| `ler_comando` | Leitura de uma linha com `syscall` e validação do formato da entrada |
| `tentar_mover` | Movimentação, limites, obstáculos, consumo de energia e limpeza automática |
| `verificar_fim` | Verificação das condições de vitória e derrota |
| Procedimentos gráficos | Desenho do mapa, do robô, das barras, dos números e das mensagens do HUD |

A implementação utiliza `syscall` para entrada e saída, desvios condicionais no menu e na movimentação e laços para percorrer a matriz e desenhar a interface. As instruções `lw` e `sw` acessam as variáveis de estado; `lbu` e `sb` leem e atualizam as células do mapa. Os procedimentos recebem parâmetros e retornam resultados em registradores, como `$a0` e `$v0`. As chamadas usam `jal` e o retorno, `jr $ra`; a pilha preserva o endereço de retorno e os registradores nas rotinas que necessitam desse recurso.

O código possui **595 linhas de instruções MIPS, incluindo pseudoinstruções, e 13 procedimentos**, além do fluxo principal. A contagem exclui dados, diretivas, comentários, rótulos isolados e linhas vazias. Os parâmetros, retornos e critérios da contagem estão detalhados na [ficha técnica](docs/ficha-tecnica.md).

## Testes

Ao longo do desenvolvimento, utilizamos o MARS 4.5 para acompanhar o funcionamento do simulador pelo console e pelo Bitmap Display. Também foram realizados testes automatizados de integração e regressão, com 21 cenários funcionais, 26 gráficos e verificações de memória, registradores e pilha. As sequências, os resultados e as evidências estão em [docs/testes.md](docs/testes.md).

Os três casos abaixo foram extraídos dos testes já registrados. Cada caso começa em uma nova execução, com bateria 30/30, posição (0,0) e oito sujeiras. Envie cada comando ou entrada em uma linha; uma linha vazia corresponde a pressionar Enter sem digitar. A notação `(A D) × 14` significa repetir o par quatorze vezes.

| Caso | Entradas | Resultado esperado | Resultado observado |
| :--- | :--- | :--- | :--- |
| Funcionamento normal — U02-atualizacao | `D D E Q` | Robô em (0,2), bateria 28/30, uma célula limpa e saída voluntária | Consulta e HUD mostraram (0,2), 28/30 e limpeza 1/8; o programa encerrou com o relatório final |
| Entrada inválida — U04-persistir | `S D`, depois `9`, `WW`, linha vazia, `E Q` | Rejeitar as entradas inválidas, mantendo (1,0), bateria 29/30 e o aviso de bloqueio; permitir consulta e saída | Entradas rejeitadas, estado e `TRAVADO` preservados; consulta e saída funcionaram normalmente |
| Situação limite — T02 | `D D`, depois `(A D) × 14` | Bateria zero fora da base e derrota automática | O programa encerrou em (0,2), com bateria 0/30, limpeza 1/8, mensagem `DERROTA` no HUD e relatório no console |

Os demais cenários, incluindo vitória, recarga e bordas, estão em [docs/testes.md](docs/testes.md), com links para as capturas e os resultados.

## Limitações conhecidas

A execução documentada ocorreu em Linux. As instruções para Windows estão disponíveis, mas não foram verificadas nessa plataforma. Para utilizar a interface gráfica, conecte o Bitmap Display antes de iniciar o programa, evitando o bloqueio observado no MARS.

O mapa é fixo, o controle é manual e não há previsão de energia para retorno ou reinício interno da missão.

## Estrutura e documentação

```text
projeto-AOC/
├── README.md
├── LICENSE
├── src/
│   ├── robo.asm
│   └── mapa.asm
└── docs/
    ├── ficha-tecnica.md
    ├── testes.md
    ├── uso-ia.md
    └── evidencias/
        ├── gui-01/  # validação do mapa gráfico
        ├── gui-02/  # painel de bateria e progresso
        ├── gui-03/  # avisos de energia e eventos
        ├── gui-03.5/  # rótulos, valores e mensagens no HUD
        └── gui-04/  # atualização durante a execução na IDE
```

`robo.asm` contém o fluxo principal, os comandos e os procedimentos. `mapa.asm` define o ambiente e o estado da simulação. A [ficha técnica](docs/ficha-tecnica.md) explica estruturas, registradores e procedimentos; os [testes](docs/testes.md) apresentam entradas e resultados; o [registro de uso de IA](docs/uso-ia.md) descreve o apoio recebido e sua verificação.

## Vídeo de demonstração

[Demonstração CleanMIPS](https://youtu.be/s2K3U4t1O3A)

## Participação dos integrantes

O desenvolvimento foi realizado predominantemente em conjunto. Dentro dessa colaboração, as principais responsabilidades foram distribuídas da seguinte forma:

| Integrante | Principais responsabilidades |
| :--- | :--- |
| Breno Silveira | Estruturação inicial do repositório, implementação da movimentação do robô, preparação do ambiente e estruturação da interface gráfica, além da produção do vídeo de apresentação |
| Luiz Moloni | Implementação do menu interativo, do mapa e da exibição de seus elementos, condição de vitória, correção de bugs, incluindo o controle de bateria e a recarga, e continuidade da interface gráfica |

## Uso de IA e outras fontes

Utilizamos o Codex como ferramenta de apoio em partes da implementação, na revisão do código e na elaboração dos testes, incluindo componentes gráficos. As contribuições incorporadas foram verificadas no MARS 4.5 por meio dos testes de integração e regressão, com conferência de memória, registradores e imagens. Um exemplo foi a correção do alinhamento da pilha em `tentar_mover`. O registro completo está em [docs/uso-ia.md](docs/uso-ia.md).

Os materiais consultados incluem o [manual do MARS](https://dpetersanderson.github.io/Help/MarsHelpCommand.html) e as documentações de Java e Git indicadas nas instruções de instalação deste README.
