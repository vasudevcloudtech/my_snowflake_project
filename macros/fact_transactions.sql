{% macro fact_transactions() %} 

 {% set copy_sql %}
  CREATE OR REPLACE TABLE STAGE_TRANSACTIONS
        USING TEMPLATE (
            SELECT ARRAY_AGG(OBJECT_CONSTRUCT(*))
            FROM TABLE(
                INFER_SCHEMA(
                    LOCATION    => '@my_s3_stage/fact_transactions_20261212091313.txt',
                    FILE_FORMAT => 'my_csv_infer_format',
                    IGNORE_CASE => TRUE
                )
            )
        )
 {% endset %}
 {% set results = run_query(copy_sql) %}
 {% set load_sql %}
   copy into STAGE_TRANSACTIONS 
   from @my_s3_stage/fact_transactions_20261212091313.txt
   FILE_FORMAT = (FORMAT_NAME = CSV_DATA) 
   ON_ERROR = CONTINUE
 {% endset %}
 {% set results= run_query(load_sql) %}
 
 {% set sql %}
        INSERT INTO DEMOSF.PUBLIC.STAGE_DERIVED_TRANSACTIONS
        SELECT *,CURRENT_TIMESTAMP() AS PROCESSED_AT
        FROM DEMOSF.PUBLIC.STAGE_TRANSACTIONS
 {% endset %}

    {% if execute %}
        {% do run_query(sql) %}
        {{ log("Data loaded successfully", info=true) }}
    {% endif %}
 {% set sql %}
        INSERT INTO DEMOSF.PUBLIC.FACT_TRANSACTIONS
        SELECT
            s.*,
            CURRENT_TIMESTAMP()::TIMESTAMP_NTZ AS CREATED_AT,
            CURRENT_TIMESTAMP()::TIMESTAMP_NTZ AS UPDATED_AT
        FROM DEMOSF.PUBLIC.STAGE_DERIVED_TRANSACTIONS s
    {% endset %}

    {% if execute %}
        {% do run_query(sql) %}
        {{ log("Fact transactions loaded successfully", info=true) }}
    {% endif %}

{% endmacro %}    

