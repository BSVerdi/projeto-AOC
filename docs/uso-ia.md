# Registro de uso de inteligência artificial

Durante o desenvolvimento do CleanMIPS, utilizamos o Codex como ferramenta de apoio em algumas etapas da implementação e revisão do código, especialmente na representação da matriz e em rotinas do simulador. A ferramenta também auxiliou na elaboração de testes, na integração das funcionalidades e na identificação e correção de possíveis erros.

Uma das contribuições ocorreu durante os testes de integração, quando foi identificado um problema relacionado ao alinhamento da pilha no procedimento `tentar_mover`. A correção foi aplicada e verificada por meio de execuções no simulador MARS 4.5, sem comprometer o funcionamento das demais rotinas.

Além disso, a ferramenta foi utilizada como apoio na organização e revisão da documentação, incluindo o README, a ficha técnica e os registros de testes.

Os resultados das verificações estão apresentados em [testes.md](testes.md), juntamente com suas limitações. A autoria e a responsabilidade acadêmica pelo projeto pertencem aos integrantes Luiz Moloni e Breno Silveira.

Na GUI-01, o Codex revisou as rotinas gráficas existentes, seus registradores, a pilha e o endereçamento. Um auxiliar de teste abriu a ferramenta Bitmap Display original do MARS, configurou e conectou o componente e executou o Assembly. Foram inspecionadas capturas reais e comparados pixels e palavras de memória. Não houve substituição da renderização MIPS por Java ou Python; esses recursos foram usados apenas na automação e verificação dos testes.

Passaram 11 verificações gráficas e a repetição dos 21 cenários do núcleo sem a ferramenta aberta. Chamadas instrumentadas verificaram também registradores, retorno, alinhamento e limites de escrita. Não foi encontrado defeito que exigisse modificar o Assembly. O apoio documental incluiu configuração, legenda, evidências e atualização da contagem para 356 linhas de instruções.
