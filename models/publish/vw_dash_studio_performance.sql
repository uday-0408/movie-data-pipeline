select
    company_name,
    movie_count,
    avg_imdb_rating,
    avg_metascore,
    total_imdb_votes,
    usd_gross_movie_count,
    total_worldwide_gross_usd,
    avg_worldwide_gross_usd,
    oscar_winning_films,
    total_award_wins,
    first_film_year,
    latest_film_year
from {{ ref('mart_studio_performance') }}
