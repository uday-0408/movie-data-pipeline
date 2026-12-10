with movies as (

    select imdb_id, genres from {{ ref('stg_movies') }}

)

select
    m.imdb_id,
    f.index + 1                 as genre_order,
    trim(f.value::varchar)      as genre
from movies m,
lateral flatten(input => m.genres) f
where nullif(trim(f.value::varchar), '') is not null
