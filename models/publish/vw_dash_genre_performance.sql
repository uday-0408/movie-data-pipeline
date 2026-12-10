select
    genre,
    release_decade,
    decade_label,
    movie_count,
    avg_imdb_rating,
    avg_metascore,
    avg_runtime_minutes,
    total_imdb_votes,
    usd_gross_movie_count,
    total_worldwide_gross_usd,
    avg_worldwide_gross_usd,
    avg_budget_usd,
    median_roi_ratio_usd,
    oscar_winning_films,
    total_award_wins
from {{ ref('mart_genre_performance') }}
