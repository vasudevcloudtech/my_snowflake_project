{% macro fact_loans() %}

{% if execute %}

    {# 1. Clear previous run's staging data #}
    {% set truncate_sql %}
        TRUNCATE TABLE DEMOSF.PUBLIC.STAGE_LOANS
    {% endset %}
    {% do run_query(truncate_sql) %}
    {{ log("STAGE_LOANS truncated", info=true) }}

    {# 2. Load file from S3 stage into STAGE_LOANS #}
    {% set load_stage_sql %}
        COPY INTO DEMOSF.PUBLIC.STAGE_LOANS
        FROM @my_s3_stage/fact_loans_20261212091313.txt
        FILE_FORMAT = (FORMAT_NAME = CSV_DATA)
        ON_ERROR = CONTINUE
    {% endset %}
    {% do run_query(load_stage_sql) %}
    {{ log("Raw data loaded into STAGE_LOANS", info=true) }}

    {# 3. Cleanse, handle NULLs, and deduplicate into STAGE_DERIVED_LOANS #}
    {% set derived_sql %}
        INSERT INTO DEMOSF.PUBLIC.STAGE_DERIVED_LOANS (
            LOAN_FACT_SK,
            LOAN_ID,
            SNAPSHOT_DATE_SK,
            ACCOUNT_SK,
            CUSTOMER_SK,
            BRANCH_SK,
            PRODUCT_SK,
            DISBURSEMENT_DATE,
            MATURITY_DATE,
            SANCTIONED_AMT,
            DISBURSED_AMT,
            PRINCIPAL_OUTSTANDING_AMT,
            INTEREST_DUE_AMT,
            EMI_AMT,
            INTEREST_RATE_PCT,
            DAYS_PAST_DUE,
            LOAN_STATUS,
            IS_NPA,
            CREATED_AT,
            PROCESSED_AT
        )
        SELECT
            COALESCE(LOAN_FACT_SK, -1)                      AS LOAN_FACT_SK,
            TRIM(LOAN_ID)                                   AS LOAN_ID,
            COALESCE(SNAPSHOT_DATE_SK, -1)                  AS SNAPSHOT_DATE_SK,
            COALESCE(ACCOUNT_SK, -1)                        AS ACCOUNT_SK,
            COALESCE(CUSTOMER_SK, -1)                       AS CUSTOMER_SK,
            COALESCE(BRANCH_SK, -1)                         AS BRANCH_SK,
            COALESCE(PRODUCT_SK, -1)                        AS PRODUCT_SK,
            COALESCE(DISBURSEMENT_DATE, '1900-01-01'::DATE) AS DISBURSEMENT_DATE,
            COALESCE(MATURITY_DATE, '1900-01-01'::DATE)     AS MATURITY_DATE,
            COALESCE(SANCTIONED_AMT, 0)                     AS SANCTIONED_AMT,
            COALESCE(DISBURSED_AMT, 0)                      AS DISBURSED_AMT,
            COALESCE(PRINCIPAL_OUTSTANDING_AMT, 0)          AS PRINCIPAL_OUTSTANDING_AMT,
            COALESCE(INTEREST_DUE_AMT, 0)                   AS INTEREST_DUE_AMT,
            COALESCE(EMI_AMT, 0)                            AS EMI_AMT,
            COALESCE(INTEREST_RATE_PCT, 0)                  AS INTEREST_RATE_PCT,
            COALESCE(DAYS_PAST_DUE, 0)                      AS DAYS_PAST_DUE,
            COALESCE(UPPER(TRIM(LOAN_STATUS)), 'UNKNOWN')   AS LOAN_STATUS,
            COALESCE(UPPER(TRIM(IS_NPA)), 'N')              AS IS_NPA,
            CURRENT_TIMESTAMP()::TIMESTAMP_NTZ              AS CREATED_AT,
            CURRENT_TIMESTAMP()::TIMESTAMP_NTZ              AS PROCESSED_AT
        FROM DEMOSF.PUBLIC.STAGE_LOANS
        WHERE LOAN_ID IS NOT NULL
          AND TRIM(LOAN_ID) <> ''
        QUALIFY ROW_NUMBER() OVER (
            PARTITION BY TRIM(LOAN_ID), COALESCE(SNAPSHOT_DATE_SK, -1)
            ORDER BY DISBURSEMENT_DATE DESC NULLS LAST
        ) = 1
    {% endset %}
    {% do run_query(derived_sql) %}
    {{ log("Cleansed & deduplicated data loaded into STAGE_DERIVED_LOANS", info=true) }}

    {# 4. Load FACT_LOANS with explicit column mapping (skip existing rows) #}
    {% set fact_sql %}
        INSERT INTO DEMOSF.PUBLIC.FACT_LOANS (
            LOAN_FACT_SK,
            LOAN_ID,
            SNAPSHOT_DATE_SK,
            ACCOUNT_SK,
            CUSTOMER_SK,
            BRANCH_SK,
            PRODUCT_SK,
            DISBURSEMENT_DATE,
            MATURITY_DATE,
            SANCTIONED_AMT,
            DISBURSED_AMT,
            PRINCIPAL_OUTSTANDING_AMT,
            INTEREST_DUE_AMT,
            EMI_AMT,
            INTEREST_RATE_PCT,
            DAYS_PAST_DUE,
            LOAN_STATUS,
            IS_NPA,
            CREATED_AT,
            PROCESSED_AT,
            CREATED_DATA,
            UPDATED_AT
        )
        SELECT
            s.LOAN_FACT_SK,
            s.LOAN_ID,
            s.SNAPSHOT_DATE_SK,
            s.ACCOUNT_SK,
            s.CUSTOMER_SK,
            s.BRANCH_SK,
            s.PRODUCT_SK,
            s.DISBURSEMENT_DATE,
            s.MATURITY_DATE,
            s.SANCTIONED_AMT,
            s.DISBURSED_AMT,
            s.PRINCIPAL_OUTSTANDING_AMT,
            s.INTEREST_DUE_AMT,
            s.EMI_AMT,
            s.INTEREST_RATE_PCT,
            s.DAYS_PAST_DUE,
            s.LOAN_STATUS,
            s.IS_NPA,
            s.CREATED_AT,
            s.PROCESSED_AT,
            CURRENT_TIMESTAMP()::TIMESTAMP_NTZ AS CREATED_DATA,
            CURRENT_TIMESTAMP()::TIMESTAMP_NTZ AS UPDATED_AT
        FROM DEMOSF.PUBLIC.STAGE_DERIVED_LOANS s
        WHERE NOT EXISTS (
            SELECT 1
            FROM DEMOSF.PUBLIC.FACT_LOANS f
            WHERE f.LOAN_ID = s.LOAN_ID
              AND f.SNAPSHOT_DATE_SK = s.SNAPSHOT_DATE_SK
        )
    {% endset %}
    {% do run_query(fact_sql) %}
    {{ log("FACT_LOANS loaded successfully", info=true) }}

    {# 5. Archive original file directly in S3 using COPY FILES #}
    {% set archive_sql %}
        COPY FILES INTO @my_s3_stage/Archived_Files/
        FROM @my_s3_stage/
        FILES = ('fact_loans_20261212091313.txt')
    {% endset %}
    {% do run_query(archive_sql) %}
    {{ log("Archived file to @my_s3_stage/Archived_Files/fact_loans_20261212091313.txt", info=true) }}

    {# 6. Delete original file from S3 root #}
    {% set remove_sql %}
        REMOVE @my_s3_stage/fact_loans_20261212091313.txt
    {% endset %}
    {% do run_query(remove_sql) %}
    {{ log("Deleted original file: @my_s3_stage/fact_loans_20261212091313.txt", info=true) }}

{% endif %}

{% endmacro %}