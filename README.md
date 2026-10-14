# 📊 Análise de Mercado e Concentração no Setor de Telecomunicações em Portugal

Este projeto realiza uma análise exploratória e quantitativa sobre a evolução do mercado de telecomunicações em Portugal (serviços em pacote), com base nos dados oficiais abertos disponibilizados pela **ANACOM** (Indicador P009).

---

## 🎯 Objetivos da Análise
* **Medir a Concentração de Mercado:** Calcular o Índice Herfindahl-Hirschman (**HHI**) ao longo do tempo para avaliar o grau de concorrência e oligopólio.
* **Acompanhar a Evolução de Quotas:** Utilizar *Window Functions* (`LAG`) para medir a variação trimestre a trimestre da quota de mercado dos principais grupos empresariais (MEO/Altice, NOS, Vodafone, DIGI/NOWO).
* **Rankings Dinâmicos:** Classificar a posição de cada prestador em cada período histórico usando `RANK()`.
* **Análise por Tipo de Oferta:** Criar matrizes comparativas (*Pivot Tables*) para identificar a dominância das operadoras em pacotes **2P**, **3P** e **4/5P**.

---

## 🛠️ Tecnologias e Ferramentas
* **Linguagem:** SQL (Dialeto SQLite)
* **Ferramentas:** DB Browser for SQLite / Visual Studio Code
* **Técnicas SQL Aplicadas:** Views, Window Functions (`LAG`, `RANK`), Agregações Avançadas (`SUM`, `MAX`), Condicionais (`CASE WHEN`), Expressões de Tabela Comuns (`CTE`).

---

## 📂 Estrutura do Repositório
* `telecom_portugal.sql`: Script SQL completo e documentado contendo a criação da VIEW de dados limpos, verificações de qualidade e as consultas analíticas.
* `IndI_P009_CSV_PT.csv`: Dataset original da ANACOM contendo o histórico de quotas de mercado em Portugal.
