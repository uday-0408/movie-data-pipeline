with dedup_studio as (

    select distinct imdb_id, company_name
    from {{ ref('int_movie_production_companies') }}

),

dim_movie as (

    select * from {{ ref('dim_movie') }}

),

fact_perf as (

    select * from {{ ref('fact_movie_performance') }}

)

select
    s.company_name,
    count(*)                                as movie_count,
    round(avg(f.imdb_rating), 2)            as avg_imdb_rating,
    round(avg(f.metascore), 2)              as avg_metascore,
    sum(coalesce(f.imdb_votes, 0))          as total_imdb_votes,
    count(f.gross_worldwide_usd)            as usd_gross_movie_count,
    sum(coalesce(f.gross_worldwide_usd, 0)) as total_worldwide_gross_usd,
    round(avg(f.gross_worldwide_usd), 0)    as avg_worldwide_gross_usd,
    count_if(d.is_oscar_winner)             as oscar_winning_films,
    sum(coalesce(f.award_wins, 0))          as total_award_wins,
    min(d.release_year)                     as first_film_year,
    max(d.release_year)                     as latest_film_year
from dedup_studio s
join dim_movie d on s.imdb_id = d.imdb_id
join fact_perf f on s.imdb_id = f.imdb_id
group by s.company_name
