with movies as (

    select imdb_id, rating_histogram from {{ ref('stg_movies') }}

),

exploded as (

    select
        m.imdb_id,
        f.index + 1                        as star_rating,
        coalesce(f.value::number(18,0), 0) as vote_count
    from movies m,
    lateral flatten(input => m.rating_histogram) f

)

select
    imdb_id,
    star_rating,
    vote_count,
    round(vote_count * 100.0 / nullif(sum(vote_count) over (partition by imdb_id), 0), 2) as vote_share_pct
from exploded
