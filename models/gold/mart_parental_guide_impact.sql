with dim_movie as (

    select * from {{ ref('dim_movie') }}

),

fact_perf as (

    select * from {{ ref('fact_movie_performance') }}

)

select
    coalesce(d.certificate, 'Unrated/Unknown') as certificate,
    d.parental_intensity_tier,
    count(*)                                   as movie_count,
    round(avg(f.imdb_rating), 2)               as avg_imdb_rating,
    round(avg(f.metascore), 2)                 as avg_metascore,
    count(f.gross_worldwide_usd)               as usd_gross_movie_count,
    sum(coalesce(f.gross_worldwide_usd, 0))    as total_worldwide_gross_usd,
    round(avg(f.gross_worldwide_usd), 0)       as avg_worldwide_gross_usd,
    round(avg(f.opening_weekend_usd), 0)       as avg_opening_weekend_usd
from dim_movie d
join fact_perf f on d.imdb_id = f.imdb_id
group by coalesce(d.certificate, 'Unrated/Unknown'), d.parental_intensity_tier
