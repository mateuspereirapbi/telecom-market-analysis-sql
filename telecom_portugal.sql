-- ============================================================
-- PROJETO DE TELECOMUNICAÇÕES EM PORTUGAL - ANACOM (SQL)
-- Análise de quotas de mercado e concentração (indicador P009)
-- Dialeto: SQLite
-- ============================================================


-- ------------------------------------------------------------
-- 0. VERIFICAÇÕES DE QUALIDADE DE DADOS
-- ------------------------------------------------------------

-- 0.1 Nomes exatos dos grupos
SELECT DISTINCT Grupo_Prestador
FROM IndI_P009_CSV_PT
ORDER BY Grupo_Prestador;

-- 0.2 Duplicados: deve devolver 0 linhas.
SELECT Id_Periodo, Grupo_Prestador, Ds_Tipo_de_pacote, Ds_Segmento, COUNT(*) AS n
FROM IndI_P009_CSV_PT
GROUP BY Id_Periodo, Grupo_Prestador, Ds_Tipo_de_pacote, Ds_Segmento
HAVING COUNT(*) > 1;


-- ------------------------------------------------------------
-- CREAÇÃO DA VIEW COM OS DADOS LIMPOS (Em SQLite)
-- ------------------------------------------------------------
DROP VIEW IF EXISTS vw_quotas_limpas;

CREATE VIEW vw_quotas_limpas AS
SELECT
    Id_Periodo,
    Grupo_Prestador,
    Ds_Tipo_de_pacote,
    Ds_Segmento,
    CAST(REPLACE(Valor, ',', '.') AS FLOAT) AS quota
FROM IndI_P009_CSV_PT;


-- ------------------------------------------------------------
-- 1. ÍNDICE HHI (Concentração de mercado) - TODOS OS TRIMESTRES
-- ------------------------------------------------------------
SELECT
    Id_Periodo,
    ROUND(SUM(quota * quota), 2) AS indice_HHI
FROM vw_quotas_limpas
WHERE Ds_Tipo_de_pacote = 'Total'
  AND Ds_Segmento = 'Total'
  AND Grupo_Prestador NOT IN ('Outros', 'Sem grupo')
GROUP BY Id_Periodo
ORDER BY Id_Periodo;


-- ------------------------------------------------------------
-- 2. EVOLUÇÃO DA QUOTA DA MEO/ALTICE (Window Function LAG)
-- ------------------------------------------------------------
WITH historico_meo AS (
    SELECT
        Id_Periodo,
        quota AS share_atual,
        LAG(quota, 1) OVER (ORDER BY Id_Periodo) AS share_anterior
    FROM vw_quotas_limpas
    WHERE Grupo_Prestador LIKE '%Altice%'
      AND Ds_Tipo_de_pacote = 'Total'
      AND Ds_Segmento = 'Total'
)
SELECT
    Id_Periodo,
    share_atual,
    share_anterior,
    ROUND(share_atual - share_anterior, 2) AS variacao_pp
FROM historico_meo
ORDER BY Id_Periodo;


-- ------------------------------------------------------------
-- 3. VARIAÇÃO TRIMESTRAL DE TODOS OS GRUPOS (LAG com PARTITION BY)
-- ------------------------------------------------------------
WITH quotas_total AS (
    SELECT
        Id_Periodo,
        Grupo_Prestador,
        quota AS share_atual,
        LAG(quota, 1) OVER (PARTITION BY Grupo_Prestador ORDER BY Id_Periodo) AS share_anterior
    FROM vw_quotas_limpas
    WHERE Ds_Tipo_de_pacote = 'Total'
      AND Ds_Segmento = 'Total'
      AND Grupo_Prestador NOT IN ('Outros', 'Sem grupo')
)
SELECT
    Id_Periodo,
    Grupo_Prestador,
    share_atual,
    share_anterior,
    ROUND(share_atual - share_anterior, 2) AS variacao_pp
FROM quotas_total
ORDER BY Grupo_Prestador, Id_Periodo;


-- ------------------------------------------------------------
-- 4. RANKING DOS GRUPOS POR QUOTA EM CADA TRIMESTRE (RANK + PARTITION BY)
-- ------------------------------------------------------------
SELECT
    Id_Periodo,
    Grupo_Prestador,
    quota,
    RANK() OVER (PARTITION BY Id_Periodo ORDER BY quota DESC) AS posicao
FROM vw_quotas_limpas
WHERE Ds_Tipo_de_pacote = 'Total'
  AND Ds_Segmento = 'Total'
  AND Grupo_Prestador NOT IN ('Outros', 'Sem grupo')
ORDER BY Id_Periodo, posicao;


-- ------------------------------------------------------------
-- 5. MATRIZ COMPARATIVA POR TIPO DE PACOTE (Pivot com CASE WHEN)
-- ------------------------------------------------------------
SELECT
    Grupo_Prestador,
    MAX(CASE WHEN Ds_Tipo_de_pacote = '2P'   THEN quota END) AS share_2P,
    MAX(CASE WHEN Ds_Tipo_de_pacote = '3P'   THEN quota END) AS share_3P,
    MAX(CASE WHEN Ds_Tipo_de_pacote = '4/5P' THEN quota END) AS share_4_5P
FROM vw_quotas_limpas
WHERE Id_Periodo = '2026 T2'
  AND Ds_Segmento = 'Total'
  AND Grupo_Prestador IN ('Grupo Altice', 'Grupo NOS', 'Grupo DIGI / NOWO')
GROUP BY Grupo_Prestador
ORDER BY Grupo_Prestador;