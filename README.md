# Análise experimental do desempenho de redes: disciplina de fila x tamanho de pacote

Este repositório reúne a automação da coleta e a análise estatística de um experimento baseado em um desenho experimental DoE $2^2$. O objetivo é avaliar como duas variáveis influenciam o throughput TCP observado em uma rede local virtual:

- a disciplina de fila utilizada pelo kernel Linux;
- o tamanho do pacote transmitido (MTU).

O estudo considera quatro cenários combinados e 30 repetições por cenário, totalizando 120 medições para análise comparativa.

---

## 1. Contexto e objetivo do projeto

O experimento foi concebido para responder à seguinte pergunta:

> Como a disciplina de fila e o tamanho do pacote afetam o desempenho de uma conexão TCP em uma rede local virtual?

Foram definidos dois fatores com dois níveis cada:

- Fator A: disciplina de fila
  - nível baixo: Droptail (via `pfifo_fast`)
  - nível alto: RED (Random Early Detection)
- Fator B: tamanho do pacote
  - nível baixo: 512 bytes
  - nível alto: 1500 bytes

Essa combinação gera uma matriz experimental $2 \times 2$ com quatro cenários:

| Fator B \ Fator A | Droptail | RED |
| :--- | :--- | :--- |
| 1500 bytes | resultados_droptail_1500 | resultados_red_1500 |
| 512 bytes | resultados_droptail_512 | resultados_red_512 |

---

## 2. Ambiente experimental

O fluxo foi montado para ser executado em um ambiente composto por:

- uma máquina virtual Ubuntu Server;
- rede em modo Host-only;
- um servidor iPerf3 com IP `192.168.100.130`;
- um cliente Windows executando a automação;
- linguagem R para análise estatística;
- arquivos JSON e TXT gerados a partir das medições.

A estrutura do experimento busca controlar o máximo possível as condições de rede, permitindo comparar os cenários de forma consistente.

---

## 3. Arquivos e pastas do repositório

### [README.md](README.md)
Documentação principal do projeto, com contexto, metodologia, execução e interpretação dos resultados.

### [analise_estatistica.R](analise_estatistica.R)
Script em R responsável por:

- carregar as bibliotecas de análise e visualização;
- localizar os arquivos JSON produzidos pelo iPerf3;
- extrair métricas como throughput e retransmissões;
- consolidar os dados em uma tabela resumida;
- gerar um boxplot comparando os quatro cenários.

### [executar_testes.bat](executar_testes.bat)
Script em lote para Windows que:

- solicita ao usuário a disciplina de fila e o tamanho do pacote;
- cria a pasta correspondente ao cenário;
- executa 30 repetições do iPerf3 em modo JSON;
- salva cada rodada em um arquivo separado.

### [resultados.md](resultados.md)
Resumo textual com a consolidação dos resultados obtidos.

### [Relatorio.pdf](Relatorio.pdf) e [slide.pdf](slide.pdf)
Versões em PDF do relatório e da apresentação utilizada para contextualizar o experimento.

### Pastas de resultados
As pastas [resultados_droptail_1500](resultados_droptail_1500), [resultados_droptail_512](resultados_droptail_512), [resultados_red_1500](resultados_red_1500) e [resultados_red_512](resultados_red_512) armazenam os arquivos coletados para cada cenário experimental.

---

## 4. Metodologia experimental

### Passo 1: configuração da disciplina de fila na VM
Antes de iniciar os testes, a disciplina de controle de tráfego deve ser aplicada na interface de rede da máquina virtual.

Exemplo para Droptail:

```bash
sudo tc qdisc replace dev enp0s3 root pfifo_fast
```

Exemplo para RED:

```bash
sudo tc qdisc replace dev enp0s3 root handle 1: htb default 1
sudo tc class add dev enp0s3 parent 1: classid 1:1 htb rate 1000mbit
sudo tc qdisc add dev enp0s3 parent 1:1 red limit 100000 min 5000 max 20000 avpkt 1000 bandwidth 1000mbit
```

> O nome da interface pode variar conforme a VM; em alguns ambientes será necessário ajustar `enp0s3`.

### Passo 2: execução da coleta no Windows
No computador hospedeiro, execute [executar_testes.bat](executar_testes.bat).

O script solicita:

- a disciplina de fila (`droptail` ou `red`);
- o tamanho do pacote (`1500` ou `512`).

Com isso, ele monta o nome do cenário e cria a estrutura de arquivos para armazenar os resultados.

### Passo 3: armazenamento dos resultados
Cada rodada gera um arquivo JSON com o resultado da execução do iPerf3, além de um arquivo de ping correspondente. A organização segue o padrão:

```text
C:\iperf3\resultados_<cenario>\json\
```

Os arquivos são nomeados de forma sequencial, como `teste_1.json`, `teste_2.json`, até `teste_30.json`.

### Passo 4: análise estatística no R
Depois que as pastas com os arquivos estiverem completas, o script [analise_estatistica.R](analise_estatistica.R) processa automaticamente os quatro cenários e gera uma visão consolidada do desempenho.

---

## 5. Como o processamento foi realizado

O script em R lê os arquivos JSON gerados pelo iPerf3 e extrai, para cada rodada, as métricas principais:

- `Throughput` em Mbps;
- `Loss_Retransmits` como indicativo de retransmissões;
- coeficiente de variação do throughput.

A análise produz:

1. um dataframe detalhado com todas as rodadas;
2. um resumo estatístico por cenário;
3. uma tabela consolidada comparando os quatro cenários;
4. um boxplot com a distribuição do throughput.

---

## 6. Resultados obtidos

As medições foram consolidadas a partir dos arquivos JSON e de ping de cada cenário. O resumo abaixo representa o conjunto de 120 medições coletadas.

| Cenário | Arquivos JSON | Arquivos de ping | Throughput médio (Mbps) | Desvio padrão | CV (%) | Retransmissões totais |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| Droptail 1500 | 30 | 30 | 6360.078 | 54.575 | 0.86 | 0 |
| Droptail 512 | 30 | 30 | 4028.294 | 56.064 | 1.39 | 0 |
| RED 1500 | 30 | 30 | 6351.890 | 17.177 | 0.27 | 0 |
| RED 512 | 30 | 30 | 4005.018 | 62.081 | 1.55 | 0 |

### Interpretação breve

- O cenário com melhor throughput médio foi o Droptail com 1500 bytes, atingindo 6360.078 Mbps.
- O RED com 1500 bytes apresentou desempenho muito próximo, porém com menor variabilidade, sugerindo maior estabilidade.
- Os cenários com 512 bytes tiveram vazão inferior, indicando que o tamanho menor do pacote afetou negativamente o throughput observado.
- Não foram registradas retransmissões nas medições analisadas, o que aponta para uma comunicação estável durante os testes.

Uma análise mais detalhada está disponível em [resultados.md](resultados.md).

---

## 7. Principais conclusões

Os resultados sugerem que:

- o tamanho do pacote exerceu um impacto mais forte no throughput do que a disciplina de fila em si;
- pacotes maiores favorecem a vazão observada neste experimento;
- o RED apresentou menor dispersão para o cenário de 1500 bytes, o que pode ser interpretado como maior consistência operacional;
- a rede se comportou de forma estável, sem perdas significativas evidenciadas pelas retransmissões.

---

## 8. Próximos passos

Para evoluir a análise, as próximas etapas poderiam incluir:

- aplicação de testes estatísticos formais, como ANOVA;
- exportação dos dados para CSV para análise externa;
- geração de gráficos mais detalhados e comparativos;
- avaliação de outros cenários de tráfego e outras disciplinas de fila.

Esse repositório, portanto, oferece uma pipeline completa para coleta, organização e análise de desempenho de redes com foco em um desenho experimental $2^2$.
