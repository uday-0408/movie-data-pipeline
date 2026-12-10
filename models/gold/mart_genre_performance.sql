with genres as (

    select * from {{ ref('int_movie_genres') }}

),

dim_movie as (

    select * from {{ ref('dim_movie') }}

),

fact_perf as (

    select * from {{ ref('fact_movie_performance') }}

),

dim_year as (

    select * from {{ ref('dim_year') }}

)

select
    g.genre,
    y.release_decade,
    y.decade_label,
    count(distinct g.imdb_id)               as movie_count,
    round(avg(f.imdb_rating), 2)            as avg_imdb_rating,
    round(avg(f.metascore), 2)              as avg_metascore,
    round(avg(f.runtime_minutes), 1)        as avg_runtime_minutes,
    sum(coalesce(f.imdb_votes, 0))          as total_imdb_votes,
    count(f.gross_worldwide_usd)            as usd_gross_movie_count,
    sum(coalesce(f.gross_worldwide_usd, 0)) as total_worldwide_gross_usd,
    round(avg(f.gross_worldwide_usd), 0)    as avg_worldwide_gross_usd,
    round(avg(f.budget_usd), 0)             as avg_budget_usd,
    round(median(case when f.gross_comparison_currency = 'USD' then f.gross_to_budget_ratio end), 4) as median_roi_ratio_usd,
    count_if(d.is_oscar_winner)             as oscar_winning_films,
    sum(coalesce(f.award_wins, 0))          as total_award_wins
from genres g
join dim_movie d on g.imdb_id = d.imdb_id
join fact_perf f on g.imdb_id = f.imdb_id
join dim_year  y on d.release_year = y.release_year
group by g.genre, y.release_decade, y.decade_label
