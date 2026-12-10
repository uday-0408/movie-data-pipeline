with movies as (

    select imdb_id, languages from {{ ref('stg_movies') }}

)

select
    m.imdb_id,
    f.index + 1                                 as language_order,
    trim(f.value::varchar)                      as language_name,
    (trim(f.value::varchar) = 'None')           as is_silent_none_flag
from movies m,
lateral flatten(input => m.languages) f
where {{ clean_text('f.value::varchar') }} is not null
