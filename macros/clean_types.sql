{% macro clean_text(col, case=none) -%}
  {%- set expr = 'nullif(trim(' ~ col ~ "), '')" -%}
  {%- if case == 'lower' -%}lower({{ expr }})
  {%- elif case == 'upper' -%}upper({{ expr }})
  {%- else -%}{{ expr }}
  {%- endif -%}
{%- endmacro %}

{% macro to_int(col, precision=10, default=none) -%}
  {%- set expr = 'try_to_number(' ~ clean_text(col) ~ ', ' ~ precision ~ ', 0)' -%}
  {%- if default is not none -%}coalesce({{ expr }}, {{ default }})
  {%- else -%}{{ expr }}
  {%- endif -%}
{%- endmacro %}

{% macro to_dec(col, precision=10, scale=2) -%}
  try_to_decimal({{ clean_text(col) }}, {{ precision }}, {{ scale }})
{%- endmacro %}

{% macro to_iso_date(col) -%}
  try_to_date({{ clean_text(col) }}, 'YYYY-MM-DD')
{%- endmacro %}

{% macro to_json_array(col) -%}
  as_array(try_parse_json({{ clean_text(col) }}))
{%- endmacro %}
