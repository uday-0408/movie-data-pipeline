with hist as (

    select * from {{ ref('int_movie_rating_histogram') }}

),

dim_movie as (

    select * from {{ ref('dim_movie') }}

)

select
    h.imdb_id,
    d.title,
    d.release_year,
    d.release_decade,
    d.primary_genre,
    h.star_rating,
    h.vote_count,
    h.vote_share_pct
from hist h
join dim_movie d on h.imdb_id = d.imdb_id
