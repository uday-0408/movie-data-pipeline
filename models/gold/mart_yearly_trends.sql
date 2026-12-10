with dim_movie as (

    select * from {{ ref('dim_movie') }}

),

fact_perf as (

    select * from {{ ref('fact_movie_performance') }}

),

dim_year as (

    select * from {{ ref('dim_year') }}

)

select
    y.release_year,
    y.release_decade,
    y.decade_label,
    y.cinema_era,
    y.is_partial_year,
    count(*)                                                                as movie_count,
    count_if(d.has_imdb_rating)                                             as rated_movie_count,
    count(f.gross_worldwide_usd)                                            as usd_gross_movie_count,
    count(f.budget_usd)                                                     as usd_budget_movie_count,
    round(count_if(d.has_imdb_rating) * 100.0 / nullif(count(*), 0), 2)     as pct_with_imdb_rating,
    round(count_if(d.has_worldwide_gross) * 100.0 / nullif(count(*), 0), 2) as pct_with_worldwide_gross,
    round(avg(f.imdb_rating), 2)                                            as avg_imdb_rating,
    round(median(f.imdb_rating), 2)                                         as median_imdb_rating,
    round(avg(f.metascore), 2)                                              as avg_metascore,
    round(avg(f.runtime_minutes), 1)                                        as avg_runtime_minutes,
    sum(coalesce(f.imdb_votes, 0))                                          as total_imdb_votes,
    sum(coalesce(f.gross_worldwide_usd, 0))                                 as total_worldwide_gross_usd,
    round(avg(f.gross_worldwide_usd), 0)                                    as avg_worldwide_gross_usd,
    round(median(f.gross_worldwide_usd), 0)                                 as median_worldwide_gross_usd,
    sum(coalesce(f.budget_usd, 0))                                          as total_budget_usd,
    round(avg(f.budget_usd), 0)                                             as avg_budget_usd,
    round(avg(case when f.gross_comparison_currency = 'USD' then f.gross_to_budget_ratio end), 4) as avg_gross_to_budget_ratio,
    sum(coalesce(f.award_wins, 0))                                          as total_award_wins,
    count_if(d.is_oscar_winner)                                             as oscar_winning_films
from dim_movie d
join fact_perf f on d.imdb_id = f.imdb_id
join dim_year  y on d.release_year = y.release_year
group by y.release_year, y.release_decade, y.decade_label, y.cinema_era, y.is_partial_year
