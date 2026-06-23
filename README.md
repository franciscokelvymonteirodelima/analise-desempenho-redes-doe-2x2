# Avaliação de desempenho de redes: disciplinas de fila vs. tamanho de pacote

Este repositório reúne a automação de coleta e a análise estatística de um experimento de desempenho de redes baseado em um desenho experimental DoE $2^2$. O objetivo é avaliar como duas variáveis influenciam a vazão útil da rede em um ambiente de laboratório virtual:

- disciplina de fila no Linux;
- tamanho do pacote transmitido (MTU).

O experimento considera quatro cenários combinados e 30 repetições por cenário, totalizando 120 medições para análise comparativa.

---

## 1. Objetivo do projeto

O projeto foi desenvolvido para responder à seguinte pergunta experimental:

> Como a disciplina de fila utilizada pelo kernel Linux e o tamanho do pacote influenciam o throughput TCP observado em uma rede local virtual?

Para isso, foram definidos dois fatores com dois níveis cada um:

- Fator A: disciplina de fila
  - nível baixo: Droptail (`pfifo_fast`)
  - nível alto: RED (`Random Early Detection`)
- Fator B: tamanho do pacote
  - nível baixo: 512 bytes
  - nível alto: 1500 bytes

Isso gera uma matriz experimental $2 \times 2$ com quatro combinações possíveis.

---

## 2. Estrutura experimental do DoE $2^2$

| Fator B \ Fator A | Droptail | RED |
| :--- | :--- | :--- |
| 1500 bytes | `resultados_droptail_1500` | `resultados_red_1500` |
| 512 bytes | `resultados_droptail_512` | `resultados_red_512` |

Cada cenário é executado 30 vezes, o que permite observar variabilidade interna e comparar o desempenho de forma mais robusta.

---

## 3. Arquivos presentes no repositório

### [README.md](README.md)
Documentação geral do projeto, explicando o contexto, a metodologia, a execução e a interpretação dos resultados.

### [analise_estatistica.R](analise_estatistica.R)
Script em R responsável por:

- carregar bibliotecas de análise e visualização;
- localizar os arquivos JSON gerados pelo iPerf3;
- extrair métricas de desempenho de cada rodada;
- consolidar os dados em uma tabela resumida;
- gerar um boxplot comparando os quatro cenários.

### [executar_testes.bat](executar_testes.bat)
Script em lote para Windows que:

- solicita ao usuário a disciplina de fila e o tamanho do pacote;
- cria uma pasta específica para o cenário escolhido;
- executa 30 repetições do iPerf3 em modo JSON;
- salva cada rodada em um arquivo `.json` separado.

---

## 4. Ambiente e ferramentas utilizadas

O fluxo do projeto pressupõe um ambiente com:

- máquina virtual Ubuntu Server;
- rede em modo Host-only;
- servidor com IP `192.168.100.130`;
- cliente Windows executando o script de automação;
- ferramenta iPerf3 para geração de tráfego TCP;
- linguagem R com RStudio para análise dos dados.

A ideia geral é simples:

1. configurar a disciplina de fila na máquina virtual;
2. executar o teste repetidamente pelo script batch;
3. coletar os resultados em arquivos JSON;
4. processar esses arquivos no R para transformar os dados brutos em métricas interpretáveis.

---

## 5. Como executar o projeto

### Passo 1: configurar a disciplina de fila na VM
Antes de iniciar os testes, a disciplina de controle de tráfego deve ser aplicada na interface de rede da máquina virtual. O exemplo abaixo mostra a configuração para o caso Droptail:

```bash
sudo tc qdisc replace dev enp0s3 root pfifo_fast
```

Para o cenário RED, a configuração é:

```bash
sudo tc qdisc replace dev enp0s3 root handle 1: htb default 1
sudo tc class add dev enp0s3 parent 1: classid 1:1 htb rate 1000mbit
sudo tc qdisc add dev enp0s3 parent 1:1 red limit 100000 min 5000 max 20000 avpkt 1000 bandwidth 1000mbit
```

> O nome da interface pode mudar conforme a máquina virtual, então o valor `enp0s3` pode precisar ser ajustado.

### Passo 2: executar o script batch no Windows
No computador hospedeiro, execute o arquivo [executar_testes.bat](executar_testes.bat).

O script irá pedir:

- a disciplina de fila (`droptail` ou `red`);
- o tamanho do pacote (`1500` ou `512`).

Com base nisso, ele monta um nome de cenário, por exemplo:

- `droptail_1500`
- `red_512`

### Passo 3: coletar os arquivos JSON
O batch cria uma pasta com o padrão:

```text
C:\iperf3\resultados_<cenario>\json\
```

Cada rodada gera um arquivo JSON com o resultado da execução do iPerf3. O arquivo é nomeado como `teste_1.json`, `teste_2.json`, até `teste_30.json`.

### Passo 4: rodar a análise no R
Depois que as pastas com os JSONs forem preenchidas, execute o script [analise_estatistica.R](analise_estatistica.R).

Ele assume que os dados estão localizados em:

```r
C:/iperf3/resultados_<cenario>/json/
```

e processa automaticamente os quatro cenários esperados.

---

## 6. Como funciona o script batch

O arquivo [executar_testes.bat](executar_testes.bat) é o ponto de entrada da coleta de dados. Ele realiza as seguintes etapas:

1. define o IP da máquina virtual (`192.168.100.130`);
2. define o caminho do executável do iPerf3 (`C:\iperf3`);
3. solicita ao usuário o cenário desejado;
4. cria a estrutura de pastas para salvar os resultados;
5. executa 30 vezes o comando do iPerf3;
6. grava cada saída em um arquivo JSON separado;
7. aguarda 2 segundos entre as repetições para reduzir sobreposição de execuções.

Os parâmetros do iPerf3 utilizados são:

- `-c <ip>` para indicar o servidor;
- `-J` para gerar saída em JSON;
- `-M 512` para limitar o tamanho do pacote a 512 bytes quando solicitado.

Esse script é importante porque automação a coleta e mantém uma organização consistente dos experimentos.

---

## 7. Como funciona o script em R

O script [analise_estatistica.R](analise_estatistica.R) faz a leitura e a consolidação dos dados. Em linhas gerais, ele:

1. carrega as bibliotecas necessárias:
   - `jsonlite` para leitura de JSON;
   - `dplyr` para manipulação dos dados;
   - `stringr` para operações com strings;
   - `ggplot2` para visualização.
2. define uma função chamada `processar_cenario()`;
3. percorre todos os arquivos JSON de um cenário;
4. extrai, para cada rodada:
   - `Throughput` em Mbps;
   - número de retransmissões (`Loss_Retransmits`);
5. monta um dataframe detalhado com as colunas:
   - `Cenario`
   - `Rodada`
   - `Throughput`
   - `Loss_Retransmits`
6. calcula um resumo com:
   - throughput médio;
   - total de retransmissões;
   - coeficiente de variação do throughput.
7. gera uma tabela consolidada com os quatro cenários;
8. cria um boxplot comparando o throughput entre os cenários.

Esse fluxo transforma os arquivos JSON em métricas prontas para interpretação.

---

## 8. Métricas extraídas

As principais métricas analisadas pelo R são:

- `Throughput` em Mbps
- `Loss_Retransmits` como proxy de perda de pacotes/retransmissões
- `Coef. Variação CV (%)` para medir a dispersão do throughput

Essas medidas ajudam a comparar se uma disciplina de fila ou um tamanho de pacote provoca maior estabilidade ou maior vazão útil.

---

## 9. Resultados esperados

Ao concluir a execução do fluxo completo, espera-se obter:

- uma tabela consolidada com os quatro cenários;
- um resumo estatístico de cada cenário;
- um gráfico de caixa (boxplot) comparando o throughput entre as combinações experimentais.

Esses resultados permitem identificar padrões como:

- melhor desempenho com determinada disciplina de fila;
- impacto do tamanho do pacote na vazão;
- maior ou menor variabilidade entre repetições.

---

## 10. Análise dos resultados coletados

As pastas de resultados foram verificadas diretamente e consolidadas com base nos arquivos JSON de cada cenário. Cada pasta contém 30 arquivos JSON de iPerf3 e 30 arquivos de ping, totalizando 120 medições de throughput e 120 registros auxiliares de conectividade.

### Tabela consolidada

| Cenário | Arquivos JSON | Arquivos de ping | Throughput médio (Mbps) | Desvio padrão | CV (%) | Retransmissões totais |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| Droptail 1500 | 30 | 30 | 6360.078 | 54.575 | 0.86 | 0 |
| Droptail 512 | 30 | 30 | 4028.294 | 56.064 | 1.39 | 0 |
| RED 1500 | 30 | 30 | 6351.890 | 17.177 | 0.27 | 0 |
| RED 512 | 30 | 30 | 4005.018 | 62.081 | 1.55 | 0 |

### Interpretação breve

- O cenário com melhor desempenho foi o Droptail com 1500 bytes, com throughput médio de 6360.078 Mbps.
- O RED com 1500 bytes apresentou desempenho muito próximo, porém com menor variabilidade, o que sugere maior estabilidade.
- Os cenários com 512 bytes tiveram menor vazão, indicando que o tamanho menor do pacote afetou negativamente o throughput observado neste experimento.
- Não foram registradas retransmissões nas medições analisadas, o que aponta para uma comunicação estável durante os testes.

Uma versão mais detalhada com análise textual e tabela resumida está disponível em [resultados.md](resultados.md).

---

## 11. Observações importantes

- O projeto depende de um servidor iPerf3 ativo e acessível no IP configurado.
- O script R assume que os arquivos JSON já foram gerados e organizados nas pastas esperadas.
- O script batch não faz uma validação muito robusta das entradas; ele pressupõe que o usuário informe valores compatíveis com o experimento.
- Para uso mais profissional, é possível evoluir o projeto adicionando exportação para CSV, gráficos mais detalhados e análise estatística mais formal, como ANOVA.

---

## 12. Resumo do fluxo completo

O fluxo completo do projeto é:

1. aplicar a disciplina de fila na VM;
2. executar [executar_testes.bat](executar_testes.bat) no Windows;
3. coletar os arquivos JSON em `C:\iperf3\resultados_<cenario>\json`;
4. executar [analise_estatistica.R](analise_estatistica.R);
5. interpretar a tabela consolidada e o boxplot final.

Esse repositório, portanto, cobre tanto a etapa de automação da coleta quanto a etapa de análise estatística dos dados, oferecendo uma pipeline completa para o experimento de redes.
