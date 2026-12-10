with movies as (

    select imdb_id, interests from {{ ref('stg_movies') }}

)

select
    m.imdb_id,
    f.index + 1                 as interest_order,
    trim(f.value::varchar)      as interest
from movies m,
lateral flatten(input => m.interests) f
where nullif(trim(f.value::varchar), '') is not null
