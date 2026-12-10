with dedup_role_movie as (

    select
        person_id,
        max(person_name)  as person_name,
        role_type,
        imdb_id,
        min(credit_order) as best_credit_order
    from {{ ref('int_movie_credits') }}
    where person_id is not null
    group by person_id, role_type, imdb_id

),

dim_movie as (

    select * from {{ ref('dim_movie') }}

),

fact_perf as (

    select * from {{ ref('fact_movie_performance') }}

)

select
    rm.person_id,
    max(rm.person_name)                      as person_name,
    rm.role_type,
    count(*)                                 as movie_count,
    count_if(rm.best_credit_order <= 3)      as lead_credit_movie_count,
    round(avg(f.imdb_rating), 2)             as avg_imdb_rating,
    round(avg(f.metascore), 2)               as avg_metascore,
    sum(coalesce(f.imdb_votes, 0))           as total_imdb_votes,
    sum(coalesce(f.gross_worldwide_usd, 0))  as total_worldwide_gross_usd,
    round(avg(f.gross_worldwide_usd), 0)     as avg_worldwide_gross_usd,
    count_if(d.is_oscar_winner)              as oscar_winning_films,
    sum(coalesce(f.prestigious_award_wins, 0)) as total_prestigious_award_wins,
    min(d.release_year)                      as first_film_year,
    max(d.release_year)                      as latest_film_year
from dedup_role_movie rm
join dim_movie d on rm.imdb_id = d.imdb_id
join fact_perf f on rm.imdb_id = f.imdb_id
group by rm.person_id, rm.role_type
