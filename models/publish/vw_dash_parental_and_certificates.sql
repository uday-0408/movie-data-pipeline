select
    certificate,
    parental_intensity_tier,
    movie_count,
    avg_imdb_rating,
    avg_metascore,
    usd_gross_movie_count,
    total_worldwide_gross_usd,
    avg_worldwide_gross_usd,
    avg_opening_weekend_usd
from {{ ref('mart_parental_guide_impact') }}
