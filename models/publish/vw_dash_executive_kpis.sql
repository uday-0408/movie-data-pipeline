with dim_movie as (

    select * from {{ ref('dim_movie') }}

),

fact_perf as (

    select * from {{ ref('fact_movie_performance') }}

)

select
    count(*)                                                     as total_unique_films,
    min(d.release_year)                                          as earliest_year,
    max(d.release_year)                                          as latest_year,
    count(distinct d.release_year)                               as total_years_covered,
    round(avg(f.imdb_rating), 2)                                 as overall_avg_imdb_rating,
    round(avg(f.metascore), 1)                                   as overall_avg_metascore,
    round(avg(f.runtime_minutes), 1)                             as overall_avg_runtime_minutes,
    sum(coalesce(f.imdb_votes, 0))                               as total_imdb_votes,
    sum(coalesce(f.gross_worldwide_usd, 0))                      as total_worldwide_gross_usd,
    sum(coalesce(f.gross_us_canada_usd, 0))                      as total_us_canada_gross_usd,
    sum(coalesce(f.budget_usd, 0))                               as total_reported_budget_usd,
    count_if(d.has_worldwide_gross)                              as films_with_gross_data,
    round(count_if(d.has_worldwide_gross) * 100.0 / count(*), 2) as gross_coverage_pct,
    round(count_if(d.has_imdb_rating) * 100.0 / count(*), 2)     as rating_coverage_pct,
    count_if(d.is_oscar_winner)                                  as oscar_winning_films,
    count_if(d.is_oscar_nominee)                                 as oscar_nominated_films,
    sum(coalesce(f.award_wins, 0))                               as total_award_wins
from dim_movie d
join fact_perf f on d.imdb_id = f.imdb_id
