with movies as (

    select imdb_id, certificates_by_country from {{ ref('stg_movies') }}

)

select
    m.imdb_id,
    f.index + 1                                as cert_order,
    {{ clean_text('f.value:country::varchar') }} as country,
    {{ clean_text('f.value:rating::varchar') }}  as rating,
    {{ clean_text('f.value:notes::varchar') }}   as notes
from movies m,
lateral flatten(input => m.certificates_by_country) f
