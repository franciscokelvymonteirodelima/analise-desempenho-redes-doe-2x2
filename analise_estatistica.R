# 1. CARREGAR AS BIBLIOTECAS
library(jsonlite)
library(dplyr)
library(stringr)
library(ggplot2)

# 2. FUNÇÃO PARA EXTRAÇÃO E CONSOLIDAÇÃO DOS CENÁRIOS
processar_cenario <- function(nome_cenario) {
  pasta_json <- paste0("C:/iperf3/resultados_", nome_cenario, "/json/")
  arquivos_json <- list.files(pasta_json, pattern = "\\.json$", full.names = TRUE)
  
  if (length(arquivos_json) == 0) {
    stop(paste("Nenhum ficheiro JSON encontrado na pasta:", pasta_json))
  }
  
  dados_rodadas <- lapply(seq_along(arquivos_json), function(i) {
    
    throughput_mbps <- tryCatch({
      json_data <- fromJSON(arquivos_json[i])
      val <- json_data$end$sum_received$bits_per_second / 1e6
      if (is.null(val) || length(val) == 0) NA_real_ else as.numeric(val[1])
    }, error = function(e) NA_real_)
    
    retransmissions <- tryCatch({
      json_data <- fromJSON(arquivos_json[i])
      val <- json_data$end$sum_sent$retransmits
      if (is.null(val) || length(val) == 0) NA_real_ else as.numeric(val[1])
    }, error = function(e) NA_real_)
    
    data.frame(
      Cenario          = as.character(nome_cenario)[1],
      Rodada           = as.integer(i),
      Throughput       = ifelse(is.null(throughput_mbps) || length(throughput_mbps) == 0, NA_real_, throughput_mbps[1]),
      Loss_Retransmits = ifelse(is.null(retransmissions) || length(retransmissions) == 0, NA_real_, retransmissions[1]),
      stringsAsFactors = FALSE
    )
    
  }) %>% bind_rows()
  
  sumario <- dados_rodadas %>%
    summarise(
      Cenario                      = nome_cenario,
      `Throughput Médio (Mbps)`    = mean(Throughput, na.rm = TRUE),
      `Packet Loss (Retransm.)`    = sum(Loss_Retransmits, na.rm = TRUE),
      `Coef. Variação CV (%)`      = (sd(Throughput, na.rm = TRUE) / mean(Throughput, na.rm = TRUE)) * 100
    )
  
  return(list(detalhado = dados_rodadas, sumario = sumario))
}

# 3. PROCESSAR OS 4 CENÁRIOS DA MATRIZ EXPERIMENTAL
dt_1500  <- processar_cenario("droptail_1500")
dt_512   <- processar_cenario("droptail_512")
red_1500 <- processar_cenario("red_1500")
red_512  <- processar_cenario("red_512")

# 4. GERAR TABELA FINAL CONSOLIDADA
tabela_final <- bind_rows(
  dt_1500$sumario,
  dt_512$sumario,
  red_1500$sumario,
  red_512$sumario
)
print("=== TABELA DE MÉRICAS CONSOLIDADA ===")
print(tabela_final)

# 5. GERAR GRÁFICO BOXPLOT
dados_completos <- bind_rows(
  dt_1500$detalhado,
  dt_512$detalhado,
  red_1500$detalhado,
  red_512$detalhado
)

ggplot(dados_completos, aes(x = Cenario, y = Throughput, fill = Cenario)) +
  geom_boxplot() +
  theme_minimal() +
  labs(
    title = "Comparação de Throughput entre Cenários",
    x     = "Cenário Experimental",
    y     = "Throughput (Mbps)"
  )