/*
PROPOSED MICROSOFT FABRIC WAREHOUSE T-SQL
Status: unexecuted - not applied to any external system.

This script creates proposed landing, dimension and fact structures only.
It does not create or replace any existing source table.
*/

CREATE SCHEMA ehe_src;
CREATE SCHEMA ehe;

-- Proposed source landing shape; populated from approved Fabric ingestion of
-- projects/ehe/inputs/datasets/ehe_census.csv.
CREATE TABLE ehe_src.ehe_census_csv_landing (
    time_period varchar(6) NOT NULL,
    time_identifier varchar(20) NOT NULL,
    geographic_level varchar(20) NOT NULL,
    country_code varchar(20) NULL,
    country_name varchar(100) NULL,
    region_code varchar(20) NULL,
    region_name varchar(100) NULL,
    old_la_code varchar(20) NULL,
    new_la_code varchar(20) NULL,
    la_name varchar(150) NULL,
    breakdown_topic varchar(30) NOT NULL,
    breakdown varchar(150) NOT NULL,
    child_count varchar(20) NOT NULL,
    child_percent varchar(20) NOT NULL,
    rate_per_100 varchar(20) NOT NULL
);

CREATE TABLE ehe.dim_reporting_period (
    ReportingPeriodKey bigint NOT NULL,
    AcademicPeriodCode varchar(6) NOT NULL,
    CensusTerm varchar(20) NOT NULL,
    AcademicPeriodDisplay varchar(20) NULL,
    SourceRowCount int NULL
);

CREATE TABLE ehe.dim_geography (
    ReportingGeographyKey bigint NOT NULL,
    GeographicLevel varchar(20) NOT NULL,
    CountryCode varchar(20) NULL,
    CountryName varchar(100) NULL,
    RegionCode varchar(20) NULL,
    RegionName varchar(100) NULL,
    OldLACode varchar(20) NULL,
    NewLACode varchar(20) NULL,
    LAName varchar(150) NULL
);

CREATE TABLE ehe.dim_breakdown (
    BreakdownKey bigint NOT NULL,
    BreakdownTopic varchar(30) NOT NULL,
    BreakdownCategory varchar(150) NOT NULL
);

CREATE TABLE ehe.dim_suppression_status (
    SuppressionStatusKey int NOT NULL,
    StatusCode varchar(20) NOT NULL,
    StatusMeaning varchar(100) NOT NULL
);

CREATE TABLE ehe.fact_ehe_census_snapshot (
    ReportingPeriodKey bigint NOT NULL,
    ReportingGeographyKey bigint NOT NULL,
    BreakdownKey bigint NOT NULL,
    PublishedCount bigint NULL,
    PublishedPercent decimal(5,2) NULL,
    PublishedRatePer100 decimal(9,7) NULL,
    CountStatusKey int NOT NULL,
    PercentStatusKey int NOT NULL,
    RateStatusKey int NOT NULL,
    LoadTimestampUtc datetime2(3) NOT NULL
);
