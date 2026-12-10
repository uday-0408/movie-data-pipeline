select
    country_name,
    release_decade,
    decade_label,
    movie_count,
    avg_imdb_rating,
    avg_metascore,
    total_worldwide_gross_usd,
    oscar_winning_films
from {{ ref('mart_country_stats') }}
