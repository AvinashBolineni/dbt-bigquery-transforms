-- cents_to_dollars.sql
-- Lots of raw tables store prices in cents. This avoids repeating
-- the same cast/divide everywhere.

{% macro cents_to_dollars(column_name) %}
    round(cast({{ column_name }} as numeric) / 100.0, 2)
{% endmacro %}
