with movies as (

    select * from {{ ref('stg_movies') }}

)

select
    imdb_id,
    coalesce(release_year, search_year)                                       as release_year,
    listing_rank,
    top_rated_rank,
    runtime_minutes,
    imdb_rating,
    imdb_votes,
    metascore,
    user_reviews_count,
    critic_reviews_count,

    budget_amount,
    budget_currency,
    gross_us_canada_amount,
    gross_us_canada_currency,
    gross_worldwide_amount,
    gross_worldwide_currency,
    opening_weekend_us_canada_amount,
    opening_weekend_us_canada_currency,
    gross_minus_budget,
    gross_to_budget_ratio,
    gross_comparison_currency,

    -- Isolate USD figures so downstream aggregations never sum mixed currencies
    case when budget_currency = 'USD'                    then budget_amount end                    as budget_usd,
    case when gross_us_canada_currency = 'USD'           then gross_us_canada_amount end           as gross_us_canada_usd,
    case when gross_worldwide_currency = 'USD'           then gross_worldwide_amount end           as gross_worldwide_usd,
    case when opening_weekend_us_canada_currency = 'USD' then opening_weekend_us_canada_amount end as opening_weekend_usd,
    case when gross_comparison_currency = 'USD'          then gross_minus_budget end               as gross_minus_budget_usd,

    award_wins,
    award_nominations,
    prestigious_award_wins,
    prestigious_award_nominations,
    genre_count,
    country_count,
    language_count,
    cast_total,
    keywords_total,
    certificates_total
from movies
