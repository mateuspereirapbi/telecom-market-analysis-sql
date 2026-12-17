# 📊 Análise de Mercado e Concentração no Setor de Telecomunicações em Portugal

Este projeto analisa a evolução do mercado de telecomunicações em Portugal (serviços em pacote) entre 2018 e 2026, com base nos dados oficiais abertos da **ANACOM** (Indicador P009).

---

## 🎯 Objetivos da Análise

* **Medir a Concentração de Mercado:** Calcular o Índice Herfindahl-Hirschman (**HHI**) por grupo económico ao longo do tempo, para avaliar o grau de concorrência.
* **Acompanhar a Evolução de Quotas:** Utilizar *Window Functions* (`LAG`) para medir a variação trimestre a trimestre da quota dos principais grupos (MEO/Altice, NOS, Vodafone, DIGI/NOWO).
* **Rankings Dinâmicos:** Classificar a posição de cada grupo em cada trimestre usando `RANK()`.
* **Análise por Tipo de Oferta:** Criar matrizes comparativas (*pivot*) para identificar a posição de cada grupo nos pacotes **2P**, **3P** e **4/5P**.

---

## 📈 Principais Resultados

* **Mercado muito concentrado:** o HHI esteve sempre acima de 3 300 (o limiar de "muito concentrado" é 2 500), com um máximo de **3 395 em 2024**.
* **Efeito da entrada da DIGI:** desde o fim de 2024, o HHI desce de forma contínua, até **3 340 no 2.º trimestre de 2026**.
* **Quotas em 2026 T2 (total):** Altice 41,3%, NOS 34,8%, Vodafone 20,3%, DIGI/NOWO 3,4%.
* **Diferença entre pacotes:** o grupo DIGI/NOWO já tem **10,8% do 2P**, mas apenas **0,4% do 4/5P**, onde a Altice lidera com 43%.

---

## 🔍 Qualidade dos Dados

Na tabela original há uma linha por **prestador**, e não por grupo (por exemplo, o Grupo NOS inclui NOS Comunicações, NOS Madeira e NOS Açores). A Vodafone aparece como "Sem grupo". Por isso, a vista `vw_quotas_grupo` soma
