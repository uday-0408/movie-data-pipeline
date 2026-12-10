{% macro parse_partial_date(col_expr) -%}
  case
    when regexp_like(trim({{ col_expr }}), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$')
      then try_to_date(trim({{ col_expr }}), 'YYYY-MM-DD')
    when regexp_like(trim({{ col_expr }}), '^[0-9]{4}-[0-9]{2}$')
      then try_to_date(trim({{ col_expr }}) || '-01', 'YYYY-MM-DD')
    when regexp_like(trim({{ col_expr }}), '^[0-9]{4}$')
      then try_to_date(trim({{ col_expr }}) || '-01-01', 'YYYY-MM-DD')
    else null
  end
{%- endmacro %}
