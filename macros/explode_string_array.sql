{% macro explode_string_array(array_col, order_col, value_col) -%}
select
    m.imdb_id,
    f.index + 1            as {{ order_col }},
    trim(f.value::varchar) as {{ value_col }}
from {{ ref('stg_movies') }} m,
lateral flatten(input => m.{{ array_col }}) f
where {{ clean_text('f.value::varchar') }} is not null
{%- endmacro %}
