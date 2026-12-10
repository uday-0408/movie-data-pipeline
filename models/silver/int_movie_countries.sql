with movies as (

    select imdb_id, countries_of_origin from {{ ref('stg_movies') }}

)

select
    m.imdb_id,
    f.index + 1                 as country_order,
    trim(f.value::varchar)      as country_name
from movies m,
lateral flatten(input => m.countries_of_origin) f
where nullif(trim(f.value::varchar), '') is not null
