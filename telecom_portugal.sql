-- ============================================================
-- PROJETO DE TELECOMUNICAÇÕES EM PORTUGAL - ANACOM (SQL)
-- Análise de quotas de mercado e concentração (indicador P009)
-- Dialeto: SQLite
-- ============================================================


-- ------------------------------------------------------------
-- 0. VERIFICAÇÕES DE QUALIDADE DE DADOS
-- ------------------------------------------------------------

-- 0.1 Grupos e prestadores (um grupo pode ter vários prestadores,
--     e a Vodafone aparece como 'Sem grupo')
SELECT DISTINCT Grupo_Prestador, Prestador
FROM IndI_P009_CSV_PT
ORDER BY Grupo_Prestador, Prestador;

-- 0.2 Duplicados: deve devolver 0 linhas.
SELECT Id_Periodo, Prestador, Ds_Tipo_de_pacote, Ds_Segmento, COUNT(*) AS n
FROM IndI_P009_CSV_PT
GROUP BY Id_Periodo, Prestador, Ds_Tipo_de_pacote, Ds_Segmento
HAVING COUNT(*) > 1;

-- 0.3 As quotas de cada trimestre devem somar ~100%.
SELECT Id_Periodo,
       ROUND(SUM(CAST(REPLACE(Valor, ',', '.') AS REAL)), 1) AS soma_quotas
FROM IndI_P009_CSV_PT
WHERE Ds_Tipo_de_pacote = 'Total' AND Ds_Segmento = 'Total'
GROUP BY Id_Periodo
ORDER BY Id_Periodo;


-- ------------------------------------------------------------
-- VIEW 1: QUOTAS POR PRESTADOR (dados limpos)
-- ------------------------------------------------------------
DROP VIEW IF EXISTS vw_quotas_limpas;
CREATE VIEW vw_quotas_limpas AS
SELECT
    Id_Periodo,
    Grupo_Prestador,
    Prestador,
    Ds_Tipo_de_pacote,
    Ds_Segmento,
    CAST(REPLACE(Valor, ',', '.') AS REAL) AS quota
FROM IndI_P009_CSV_PT;


-- ------------------------------------------------------------
-- VIEW 2: QUOTAS POR GRUPO ECONÓMICO
-- Soma os prestadores de cada grupo (ex.: NOS Comunicações + NOS Madeira
-- + NOS Açores). Quem não tem grupo (Vodafone, Onitelecom) conta sozinho.
-- ------------------------------------------------------------
DROP VIEW IF EXISTS vw_quotas_grupo;
CREATE VIEW vw_quotas_grupo AS
SELECT
    Id_Periodo,
    Ds_Tipo_de_pacote,
    Ds_Segmento,
    CASE WHEN Grupo_Prestador IN ('Sem grupo', 'Outros')
         THEN Prestador
         ELSE Grupo_Prestador
    END AS grupo,
    SUM(quota) AS quota
FROM vw_quotas_limpas
GROUP BY Id_Periodo, Ds_Tipo_de_pacote, Ds_Segmento, grupo;


-- ------------------------------------------------------------
-- 1. ÍNDICE HHI (Concentração de mercado) - TODOS OS TRIMESTRES
-- Soma dos quadrados das quotas de todos os grupos (0 a 10 000).
-- ------------------------------------------------------------
SELECT
    Id_Periodo,
    ROUND(SUM(quota * quota), 0) AS indice_HHI
FROM vw_quotas_grupo
WHERE Ds_Tipo_de_pacote = 'Total'
  AND Ds_Segmento = 'Total'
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
    FROM vw_quotas_grupo
    WHERE grupo = 'Grupo Altice'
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
        grupo,
        quota AS share_atual,
        LAG(quota, 1) OVER (PARTITION BY grupo ORDER BY Id_Periodo) AS share_anterior
    FROM vw_quotas_grupo
    WHERE Ds_Tipo_de_pacote = 'Total'
      AND Ds_Segmento = 'Total'
      AND grupo <> 'Outros'
)
SELECT
    Id_Periodo,
    grupo,
    ROUND(share_atual, 1) AS share_atual,
    ROUND(share_anterior, 1) AS share_anterior,
    ROUND(share_atual - share_anterior, 2) AS variacao_pp
FROM quotas_total
ORDER BY grupo, Id_Periodo;


-- ------------------------------------------------------------
-- 4. RANKING DOS GRUPOS POR QUOTA EM CADA TRIMESTRE (RANK + PARTITION BY)
-- ------------------------------------------------------------
SELECT
    Id_Periodo,
    grupo,
    ROUND(quota, 1) AS quota,
    RANK() OVER (PARTITION BY Id_Periodo ORDER BY quota DESC) AS posicao
FROM vw_quotas_grupo
WHERE Ds_Tipo_de_pacote = 'Total'
  AND Ds_Segmento = 'Total'
  AND grupo <> 'Outros'
ORDER BY Id_Periodo, posicao;


-- ------------------------------------------------------------
-- 5. MATRIZ COMPARATIVA POR TIPO DE PACOTE (Pivot com CASE WHEN)
-- ------------------------------------------------------------
SELECT
    grupo,
    ROUND(SUM(CASE WHEN Ds_Tipo_de_pacote = '2P'   THEN quota END), 1) AS share_2P,
    ROUND(SUM(CASE WHEN Ds_Tipo_de_pacote = '3P'   THEN quota END), 1) AS share_3P,
    ROUND(SUM(CASE WHEN Ds_Tipo_de_pacote = '4/5P' THEN quota END), 1) AS share_4_5P
FROM vw_quotas_grupo
WHERE Id_Periodo = '2026 T2'
  AND Ds_Segmento = 'Total'
  AND grupo IN ('Grupo Altice', 'Grupo NOS', 'Vodafone', 'Grupo DIGI / NOWO')
GROUP BY grupo
ORDER BY share_2P DESC;
