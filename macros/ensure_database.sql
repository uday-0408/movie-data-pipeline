{% macro ensure_database() %}
  {% if execute %}
    {% set db_name = target.database | trim | upper %}
    {% set results = run_query("show databases like '" ~ db_name ~ "'") %}
    {% if results.rows | length == 0 %}
      {% do run_query('create database if not exists ' ~ target.database) %}
      {{ log('Created database: ' ~ target.database, info=True) }}
    {% endif %}

    {% set prefix = (target.schema | trim) ~ '_' if target.name == 'ci' else '' %}
    {% for layer in ['silver', 'gold', 'publish'] %}
      {% set schema_name = prefix ~ layer %}
      {% do run_query('create schema if not exists ' ~ target.database ~ '.' ~ schema_name) %}
    {% endfor %}

    {% if (target.role | default('SYSADMIN') | trim | upper) != 'SYSADMIN' %}
      {% do run_query('grant usage, create schema on database ' ~ target.database ~ ' to role sysadmin') %}
      {% for layer in ['silver', 'gold', 'publish'] %}
        {% set schema_name = prefix ~ layer %}
        {% do run_query('grant all privileges on schema ' ~ target.database ~ '.' ~ schema_name ~ ' to role sysadmin') %}
        {% do run_query('grant all privileges on future tables in schema ' ~ target.database ~ '.' ~ schema_name ~ ' to role sysadmin') %}
        {% do run_query('grant all privileges on future views in schema ' ~ target.database ~ '.' ~ schema_name ~ ' to role sysadmin') %}
      {% endfor %}
    {% endif %}
  {% endif %}
{% endmacro %}
