with movies as (

    select imdb_id, production_companies from {{ ref('stg_movies') }}

)

select
    m.imdb_id,
    f.index + 1                 as company_order,
    trim(f.value::varchar)      as company_name
from movies m,
lateral flatten(input => m.production_companies) f
where nullif(trim(f.value::varchar), '') is not null
