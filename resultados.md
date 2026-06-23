# Resultados do experimento

Este documento resume os resultados obtidos a partir das pastas de coleta de cada cenário experimental.

## Resumo executivo

Os dados foram coletados em 30 repetições por cenário, com arquivos JSON de iPerf3 e arquivos de ping armazenados nas pastas correspondentes. A análise mostra que o cenário com maior throughput foi o cenário Droptail com MTU de 1500 bytes, seguido de perto pelo RED com 1500 bytes. Já os cenários com 512 bytes apresentaram valores menores de throughput, indicando que o tamanho menor do pacote reduziu a vazão observada neste ambiente.

## Tabela consolidada dos resultados

| Cenário | Arquivos JSON | Arquivos de ping | Throughput médio (Mbps) | Desvio padrão | CV (%) | Retransmissões totais |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| Droptail 1500 | 30 | 30 | 6360.078 | 54.575 | 0.86 | 0 |
| Droptail 512 | 30 | 30 | 4028.294 | 56.064 | 1.39 | 0 |
| RED 1500 | 30 | 30 | 6351.890 | 17.177 | 0.27 | 0 |
| RED 512 | 30 | 30 | 4005.018 | 62.081 | 1.55 | 0 |

## Análise breve

- O tamanho de pacote teve impacto claro no throughput: os cenários com 1500 bytes superaram os cenários com 512 bytes em cerca de 1.6 Gbps.
- A disciplina de fila apresentou efeito menor do que o tamanho do pacote no conjunto observado, porém o cenário RED com 1500 bytes apresentou a menor variabilidade, sugerindo maior estabilidade.
- O coeficiente de variação foi menor para os cenários de 1500 bytes, especialmente no RED, indicando resultados mais consistentes.
- Não foram observadas retransmissões nos arquivos analisados, o que sugere que a conexão não sofreu perdas significativas durante os testes.
