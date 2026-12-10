{% macro generate_schema_name(custom_schema_name, node) -%}
  {%- if target.name == 'ci' -%}
    {%- if custom_schema_name is none -%}
      {{ target.schema | trim }}
    {%- else -%}
      {{ target.schema | trim }}_{{ custom_schema_name | trim }}
    {%- endif -%}
  {%- else -%}
    {%- if custom_schema_name is none -%}
      {{ target.schema | trim }}
    {%- else -%}
      {{ custom_schema_name | trim }}
    {%- endif -%}
  {%- endif -%}
{%- endmacro %}
