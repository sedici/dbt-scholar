{% macro ghost_record_load_datetime() -%}
    CAST('1900-01-01 00:00:00' AS timestamp)
{%- endmacro %}
