with movies as (

    select imdb_id, certificates_by_country from {{ ref('stg_movies') }}

)

select
    m.imdb_id,
    f.index + 1                                as cert_order,
    nullif(trim(f.value:country::varchar), '') as country,
    nullif(trim(f.value:rating::varchar), '')  as rating,
    nullif(trim(f.value:notes::varchar), '')   as notes
from movies m,
lateral flatten(input => m.certificates_by_country) f
