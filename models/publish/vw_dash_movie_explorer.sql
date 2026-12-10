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
    d.imdb_id,
    d.title,
    d.original_title,
    d.release_year,
    y.release_decade,
    y.decade_label,
    y.cinema_era,
    y.is_partial_year,
    d.release_month,
    d.release_weekday,
    d.first_release_date,
    d.certificate,
    d.primary_genre,
    d.all_genres,
    d.primary_country,
    d.all_countries,
    d.primary_language,
    d.all_languages,
    d.primary_director,
    d.top_3_cast,
    d.primary_studio,
    f.runtime_minutes,
    d.runtime_bucket,
    f.imdb_rating,
    d.imdb_rating_tier,
    f.imdb_votes,
    f.metascore,
    f.top_rated_rank,
    f.listing_rank,
    f.user_reviews_count,
    f.critic_reviews_count,
    f.budget_amount,
    f.budget_currency,
    f.gross_us_canada_amount,
    f.gross_us_canada_currency,
    f.gross_worldwide_amount,
    f.gross_worldwide_currency,
    f.opening_weekend_us_canada_amount,
    f.opening_weekend_us_canada_currency,
    f.budget_usd,
    f.gross_us_canada_usd,
    f.gross_worldwide_usd,
    f.opening_weekend_usd,
    f.gross_minus_budget_usd,
    f.gross_to_budget_ratio,
    d.roi_tier,
    f.award_wins,
    f.award_nominations,
    d.prestigious_award_name,
    f.prestigious_award_wins,
    f.prestigious_award_nominations,
    d.is_oscar_winner,
    d.is_oscar_nominee,
    d.parental_intensity_tier,
    d.sex_nudity_severity,
    d.violence_gore_severity,
    d.profanity_severity,
    d.alcohol_drugs_smoking_severity,
    d.frightening_intense_scenes_severity,
    d.poster_url,
    d.plot,
    'https://www.imdb.com/title/' || d.imdb_id || '/' as imdb_url
from dim_movie d
join fact_perf f     on d.imdb_id = f.imdb_id
left join dim_year y on d.release_year = y.release_year
