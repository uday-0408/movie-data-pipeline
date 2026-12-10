with dedup_country as (

    select distinct imdb_id, country_name
    from {{ ref('int_movie_countries') }}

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
    c.country_name,
    y.release_decade,
    y.decade_label,
    count(*)                                as movie_count,
    round(avg(f.imdb_rating), 2)            as avg_imdb_rating,
    round(avg(f.metascore), 2)              as avg_metascore,
    sum(coalesce(f.gross_worldwide_usd, 0)) as total_worldwide_gross_usd,
    count_if(d.is_oscar_winner)             as oscar_winning_films
from dedup_country c
join dim_movie d on c.imdb_id = d.imdb_id
join fact_perf f on c.imdb_id = f.imdb_id
join dim_year  y on d.release_year = y.release_year
group by c.country_name, y.release_decade, y.decade_label
