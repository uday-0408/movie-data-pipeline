{% macro drop_ci_schemas(schema_prefix) %}
  {% set prefix_upper = (schema_prefix | default('') | trim | upper) %}
  {% if target.name == 'ci' and prefix_upper.startswith('CI_') %}
    {% if execute %}
      {% for layer in ['SILVER', 'GOLD', 'PUBLISH'] %}
        {% set schema_name = prefix_upper ~ '_' ~ layer %}
        {% do run_query('drop schema if exists ' ~ target.database ~ '.' ~ schema_name ~ ' cascade') %}
        {{ log('Dropped temporary CI schema: ' ~ target.database ~ '.' ~ schema_name, info=True) }}
      {% endfor %}
    {% endif %}
  {% else %}
    {{ exceptions.raise_compiler_error("Refusing to drop schemas: target must be 'ci' and schema_prefix must start with 'CI_'.") }}
  {% endif %}
{% endmacro %}
