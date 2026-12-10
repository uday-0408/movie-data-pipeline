with dim_movie as (

    select * from {{ ref('dim_movie') }}

),

dim_year as (

    select * from {{ ref('dim_year') }}

)

select
    y.release_decade,
    y.decade_label,
    count(*)                                                                      as total_films,
    round(count_if(d.has_imdb_rating) * 100.0 / count(*), 1)                      as pct_imdb_rating,
    round(count_if(d.has_metascore) * 100.0 / count(*), 1)                        as pct_metascore,
    round(count_if(d.has_worldwide_gross) * 100.0 / count(*), 1)                  as pct_worldwide_gross,
    round(count_if(d.has_budget) * 100.0 / count(*), 1)                           as pct_budget,
    round(count_if(d.parental_intensity_tier != 'unknown') * 100.0 / count(*), 1) as pct_parental_guide
from dim_movie d
join dim_year y on d.release_year = y.release_year
group by y.release_decade, y.decade_label
order by y.release_decade
