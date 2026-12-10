with credits as (

    select * from {{ ref('int_movie_credits') }}
    where person_id is not null

),

perf as (

    select * from {{ ref('fact_movie_performance') }}

),

person_movie_dedup as (

    -- Deduplicate per (person_id, imdb_id) so multi-role credits never double-count gross
    select distinct
        c.person_id,
        c.imdb_id,
        f.release_year,
        f.imdb_rating,
        f.gross_worldwide_usd,
        f.prestigious_award_wins
    from credits c
    join perf f on c.imdb_id = f.imdb_id

),

person_movie_metrics as (

    select
        person_id,
        count(distinct imdb_id)                  as distinct_movies,
        round(avg(imdb_rating), 2)               as avg_imdb_rating,
        sum(coalesce(gross_worldwide_usd, 0))    as total_worldwide_gross_usd,
        sum(coalesce(prestigious_award_wins, 0)) as total_prestigious_award_wins,
        min(release_year)                        as first_film_year,
        max(release_year)                        as latest_film_year
    from person_movie_dedup
    group by person_id

),

person_roles as (

    select
        person_id,
        max(person_name)                                                   as person_name,
        listagg(distinct role_type, ', ') within group (order by role_type) as roles_played,
        count(*)                                                           as total_credits,
        count(distinct case when role_type = 'DIRECTOR' then imdb_id end)  as movies_as_director,
        count(distinct case when role_type = 'CAST'     then imdb_id end)  as movies_as_cast,
        count(distinct case when role_type = 'WRITER'   then imdb_id end)  as movies_as_writer,
        count(distinct case when role_type = 'PRODUCER' then imdb_id end)  as movies_as_producer
    from credits
    group by person_id

)

select
    r.person_id,
    r.person_name,
    r.roles_played,
    r.total_credits,
    m.distinct_movies,
    r.movies_as_director,
    r.movies_as_cast,
    r.movies_as_writer,
    r.movies_as_producer,
    m.avg_imdb_rating,
    m.total_worldwide_gross_usd,
    m.total_prestigious_award_wins,
    m.first_film_year,
    m.latest_film_year
from person_roles r
join person_movie_metrics m on r.person_id = m.person_id
