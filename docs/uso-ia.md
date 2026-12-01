# Registro de uso de inteligência artificial

Durante o desenvolvimento do CleanMIPS, utilizamos o Codex como ferramenta de apoio em algumas etapas da implementação e revisão do código, especialmente na representação da matriz e em rotinas do simulador. A ferramenta também auxiliou na elaboração de testes, na integração das funcionalidades e na identificação e correção de possíveis erros.

Uma das contribuições ocorreu durante os testes de integração, quando foi identificado um problema relacionado ao alinhamento da pilha no procedimento `tentar_mover`. A correção foi aplicada e verificada por meio de execuções no simulador MARS 4.5, sem comprometer o funcionamento das demais rotinas.

Além disso, a ferramenta foi utilizada como apoio na organização e revisão da documentação, incluindo o README, a ficha técnica e os registros de testes.

Os resultados das verificações estão apresentados em [testes.md](testes.md), juntamente com suas limitações. A autoria e a responsabilidade acadêmica pelo projeto pertencem aos integrantes Luiz Moloni e Breno Silveira.

Na GUI-01, o Codex revisou as rotinas gráficas existentes, seus registradores, a pilha e o endereçamento. Um auxiliar de teste abriu a ferramenta Bitmap Display original do MARS, configurou e conectou o componente e executou o Assembly. Foram inspecionadas capturas reais e comparados pixels e palavras de memória. Não houve substituição da renderização MIPS por Java ou Python; esses recursos foram usados apenas na automação e verificação dos testes.

Passaram 11 verificações gráficas e a repetição dos 21 cenários do núcleo sem a ferramenta aberta. Chamadas instrumentadas verificaram também registradores, retorno, alinhamento e limites de escrita. Não foi encontrado defeito que exigisse modificar o Assembly. O apoio documental incluiu configuração, legenda, evidências e atualização da contagem para 356 linhas de instruções.

Na GUI-03.5, o Codex implementou a fonte mínima 3×5, os rótulos, números e mensagens do HUD, preservando a lógica do robô e as alterações locais deste registro. A verificação incluiu 26 execuções no Bitmap Display original, os 21 cenários do núcleo comparados com `f97ddd4`, ensaios de fonte, números e convenções MIPS e inspeção das capturas no tamanho nativo e em escala de cinza. Também foram atualizadas a documentação e a contagem para 595 linhas de instruções. Os resultados e limites estão em [testes.md](testes.md); não houve estudo com usuários nem nova revisão atribuída aos integrantes.

Na GUI-04, o Codex auditou a interface sem alterar o Assembly, instalou o JAR no caminho permanente indicado e automatizou comandos individuais pela IDE original do MARS. As capturas reais do desktop verificaram a atualização enquanto o programa aguardava entrada, separadamente da regressão dos 21 cenários funcionais, dos 26 gráficos e dos ensaios instrumentados. A investigação reproduziu um bloqueio interno do MARS ao abrir a ferramenta durante a espera pelo console e verificou a preparação e o reinício que evitam essa condição. O apoio documental incluiu o roteiro manual, os resultados, as evidências e as limitações. A automação não foi apresentada como teste manual por uma pessoa; essa validação, Windows e testes com usuários permanecem pendentes.
