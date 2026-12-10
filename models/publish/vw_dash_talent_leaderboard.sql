select
    person_id,
    person_name,
    role_type,
    movie_count,
    lead_credit_movie_count,
    avg_imdb_rating,
    avg_metascore,
    total_imdb_votes,
    total_worldwide_gross_usd,
    avg_worldwide_gross_usd,
    oscar_winning_films,
    total_prestigious_award_wins,
    first_film_year,
    latest_film_year
from {{ ref('mart_talent_leaderboard') }}
