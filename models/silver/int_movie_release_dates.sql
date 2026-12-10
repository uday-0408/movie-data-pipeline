with movies as (

    select imdb_id, release_dates from {{ ref('stg_movies') }}

)

select
    m.imdb_id,
    f.index + 1                                as release_order,
    {{ clean_text('f.value:country::varchar') }}      as country,
    {{ clean_text('f.value:date::varchar') }}         as release_date_raw,
    {{ parse_partial_date('f.value:date::varchar') }} as release_date_parsed,
    {{ clean_text('f.value:note::varchar') }}         as note
from movies m,
lateral flatten(input => m.release_dates) f
