{% set credit_groups = [
    ('DIRECTOR',             'directors',            'directors_ids',            false),
    ('WRITER',               'writers',              'writers_ids',              false),
    ('CAST',                 'cast_names',           'cast_ids',                 true),
    ('PRODUCER',             'producers',            'producers_ids',            false),
    ('COMPOSER',             'composers',            'composers_ids',            false),
    ('CINEMATOGRAPHER',      'cinematographers',     'cinematographers_ids',     false),
    ('EDITOR',               'editors',              'editors_ids',              false),
    ('CASTING_DIRECTOR',     'casting_directors',    'casting_directors_ids',    false),
    ('PRODUCTION_DESIGNER',  'production_designers', 'production_designers_ids', false),
    ('COSTUME_DESIGNER',     'costume_designers',    'costume_designers_ids',    false)
] %}

with movies as (

    select * from {{ ref('stg_movies') }}

)

{% for role_type, name_col, id_col, has_chars in credit_groups %}
select
    m.imdb_id,
    '{{ role_type }}'                                       as role_type,
    f.index + 1                                             as credit_order,
    {{ clean_text('m.' ~ id_col ~ '[f.index]::varchar') }}    as person_id,
    trim(f.value::varchar)                                  as person_name,
    {% if has_chars -%}
    as_array(m.cast_characters[f.index])                    as characters,
    nullif(array_to_string(as_array(m.cast_characters[f.index]), ', '), '') as characters_display
    {%- else -%}
    cast(null as array)                                     as characters,
    cast(null as varchar(2000))                             as characters_display
    {%- endif %}
from movies m,
lateral flatten(input => m.{{ name_col }}) f
where {{ clean_text('f.value::varchar') }} is not null
{% if not loop.last %}union all{% endif %}
{% endfor %}
