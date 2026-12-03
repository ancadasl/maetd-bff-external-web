-- ============================================================================
-- V5__bff_esquema_tablas_vistas.sql  (migracion versionada, SQL Server)
-- Esquema [marketcreatores_web_bff] del BFF web externa.
-- Estado desplegado en pre (BD CreadoresMercado), volcado de SSMS del 03/12/2026.
--   * Esquema (solo si no existe).
--   * Tablas aux_evaluation_cumulate y aux_evaluation_data (solo si no existen).
--   * 8 vistas con CREATE OR ALTER VIEW, cada una en su propio batch
--     (sin SQL dinamico): si falta una dependencia, la migracion falla.
-- Dependencias (deben existir antes):
--   marketcreators_datahw.h_reportes, h_overbidding, h_primary_data,
--     h_secondary_data, h_tipo_divisa                  (evaluations V13)
--   marketcreators_evaluation.evaluation,
--     general_evaluation_values                        (evaluations V8)
--   marketcreators_creatordata.market_creator          (creators V24)
-- NO incluido: usuario/login [MarketCreatorsWebBff], rol db_owner y
--   flyway_schema_history (los gestiona la infraestructura / Flyway).
-- Los ficheros V2_, V3_ y V4_ (un solo guion bajo) los ignora Flyway.
-- ============================================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'marketcreatores_web_bff')
EXEC sys.sp_executesql N'CREATE SCHEMA [marketcreatores_web_bff]'
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[marketcreatores_web_bff].[aux_evaluation_cumulate]') AND type in (N'U'))
BEGIN
CREATE TABLE [marketcreatores_web_bff].[aux_evaluation_cumulate](
	[csb] [numeric](18, 0) NULL,
	[anual] [numeric](18, 0) NULL,
	[month] [nvarchar](4000) NULL,
	[joint_monthly] [float] NOT NULL,
	[joint_cumulate] [float] NULL
) ON [PRIMARY]
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[marketcreatores_web_bff].[aux_evaluation_data]') AND type in (N'U'))
BEGIN
CREATE TABLE [marketcreatores_web_bff].[aux_evaluation_data](
	[csb] [numeric](18, 0) NULL,
	[anual] [numeric](18, 0) NULL,
	[month] [nvarchar](4000) NULL,
	[joint_monthly] [float] NOT NULL,
	[letter] [float] NOT NULL,
	[bonds] [float] NOT NULL,
	[bonds_subscription] [float] NULL,
	[bonds_quoting] [float] NULL,
	[bonds_trading] [numeric](38, 0) NULL,
	[bonds_electronic] [float] NULL,
	[bonds_tier] [float] NULL,
	[bonds_clients] [float] NULL,
	[bonds_strips] [float] NULL,
	[bonds_qualitative] [float] NULL,
	[bonds_second_round] [int] NULL,
	[letter_subscription] [float] NULL,
	[letter_quoting] [float] NULL,
	[letter_trading] [numeric](38, 0) NULL,
	[letter_electronic] [float] NULL,
	[letter_tier] [float] NULL,
	[letter_clients] [float] NULL,
	[letter_qualitative] [float] NULL,
	[letter_second_round] [int] NULL,
	[evaluation_id] [bigint] NOT NULL,
	[status] [varchar](255) NOT NULL
) ON [PRIMARY]
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER VIEW [marketcreatores_web_bff].[v_evaluations] AS 
SELECT h_reportes.id,
       h_reportes.evaluation_id,
       h_reportes.ev_status AS status,
       CAST(h_reportes.csb AS VARCHAR(50)) AS csb,
       h_reportes.year,
       h_reportes.month,
       h_reportes.month_numeric,
       h_reportes.joint_monthly,
       h_reportes.joint_cumulative AS cumulative,
       h_reportes.letter,
       CAST(NULL AS BIGINT) AS bonds,
       h_reportes.letter_subscription AS subscription,
       h_reportes.letter_quoting AS quoting,
       h_reportes.letter_trading AS trading,
       h_reportes.letter_electronic AS electronic,
       h_reportes.letter_tier AS tier,
       h_reportes.letter_clients AS clients,
       CAST(NULL AS BIGINT) AS strips,
       h_reportes.letter_qualitative AS qualitative,
       h_reportes.letter_round AS second_round,
       'LETTER' AS product_type
  FROM marketcreators_datahw.h_reportes
UNION ALL
SELECT h_reportes.id,
       h_reportes.evaluation_id,
       h_reportes.ev_status AS status,
       CAST(h_reportes.csb AS VARCHAR(50)) AS csb,
       h_reportes.year,
       h_reportes.month,
       h_reportes.month_numeric,
       h_reportes.joint_monthly,
       h_reportes.joint_cumulative AS cumulative,
       CAST(NULL AS BIGINT) AS letter,
       h_reportes.bonds,
       h_reportes.bonds_subscription AS subscription,
       h_reportes.bonds_quoting AS quoting,
       h_reportes.bonds_trading AS trading,
       h_reportes.bonds_electronic AS electronic,
       h_reportes.bonds_tier AS tier,
       h_reportes.bonds_clients AS clients,
       h_reportes.bonds_strips AS strips,
       h_reportes.bonds_qualitative AS qualitative,
       h_reportes.bonds_round AS second_round,
       'BOND' AS product_type
  FROM marketcreators_datahw.h_reportes
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER VIEW [marketcreatores_web_bff].[v_overbidding] AS
SELECT id, fecha as date, año as year, mes as month, cast(csb as VARCHAR) as csb, ABS(penalizacion) as penalty, type, ABS(promedio) as average
FROM marketcreators_datahw.h_overbidding
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- marketcreatores_web_bff.v_primary_auctions source

CREATE OR ALTER VIEW [marketcreatores_web_bff].[v_primary_auctions] AS
SELECT id, 
       csb, 
       evaluation_year_month, 
       product_type, 
       computable_sale, 
       total_sale,
       penalty
  from marketcreators_datahw.h_primary_data;
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER VIEW [marketcreatores_web_bff].[v_primary_chart] as
select id, 
       csb, 
       evaluation_year_month, 
       product_type, 
       total_points,
       media
  from marketcreators_datahw.h_primary_data
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER VIEW [marketcreatores_web_bff].[v_secondary_auctions] as
SELECT id,
       csb, 
       evaluation_year_month, 
       product_type, 
       basket, 
       penalty
  from marketcreators_datahw.h_secondary_data
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER VIEW [marketcreatores_web_bff].[v_secondary_chart] as
SELECT id,
       csb, 
       evaluation_year_month, 
       product_type, 
       total_points,
       media
  FROM marketcreators_datahw.h_secondary_data
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER VIEW [marketcreatores_web_bff].[v_syndicated_issues] AS
SELECT id, cast(csb as VARCHAR) as csb, year, mes as month, divisa as currency, vencimiento as expiration, tamano as size, li 
  FROM marketcreators_datahw.h_tipo_divisa
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER VIEW [marketcreatores_web_bff].[v_total_chart] as
SELECT ROW_NUMBER() OVER (ORDER BY gev.evaluation_id) AS id, mc.csb, evaluation_year_month, total_evaluation,med.media
  FROM marketcreators_evaluation.general_evaluation_values gev, 
       marketcreators_evaluation.evaluation e,
       marketcreators_creatordata.market_creator mc,
       (SELECT evaluation_id, AVG(total_evaluation) as media
          FROM marketcreators_evaluation.general_evaluation_values
        GROUP BY evaluation_id) med
 WHERE e.id = gev.evaluation_id 
   AND gev.evaluation_id = med.evaluation_id
   AND gev.market_creator_id = mc.id
   AND e.status IN ('FINISH_PRE_FINISHED','FINISH_DRAFT_FINISHED','FINISH_CLOSED_FINISHED','FINISH_CONSOLIDATED_FINISHED');
GO

