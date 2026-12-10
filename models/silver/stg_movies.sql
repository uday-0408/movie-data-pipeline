with source as (

    select * from {{ source('bronze', 'merged_movies_data') }}
    where {{ clean_text('imdb_id') }} is not null

),

deduped as (

    -- tt0061876 appears in both 1967 and 1987 CSVs; keep the latest scrape
    select *
    from source
    qualify row_number() over (
        partition by trim(imdb_id)
        order by
            try_to_timestamp_tz({{ clean_text('scraped_at') }}) desc nulls last,
            {{ to_int('search_year', 4) }} desc nulls last
    ) = 1

),

typed as (

    select
        trim(imdb_id)                                              as imdb_id,
        {{ to_int('search_year', 4) }}                             as search_year,
        {{ to_int('listing_rank') }}                               as listing_rank,
        {{ clean_text('listing_title') }}                          as listing_title,

        {{ clean_text('title') }}                                  as title,
        {{ clean_text('original_title') }}                         as original_title,
        {{ clean_text('title_type', 'lower') }}                    as title_type,
        coalesce(
            {{ to_int('release_year', 4) }},
            year({{ to_iso_date('first_release_date') }}),
            {{ to_int('search_year', 4) }}
        )                                                          as release_year,
        try_to_boolean({{ clean_text('is_adult') }})               as is_adult,
        {{ clean_text('production_status', 'lower') }}             as production_status,
        {{ clean_text('plot') }}                                   as plot,
        {{ clean_text('poster_url') }}                             as poster_url,
        {{ clean_text('certificate') }}                            as certificate,
        {{ to_int('runtime_seconds', 12) }}                        as runtime_seconds,
        {{ to_dec('runtime_minutes', 10, 1) }}                     as runtime_minutes,

        {{ clean_text('release_date') }}                           as release_date_raw,
        {{ parse_partial_date('release_date') }}                   as release_date_parsed,
        {{ clean_text('release_date_precision', 'lower') }}        as release_date_precision,
        {{ clean_text('release_date_country') }}                   as release_date_country,
        {{ to_iso_date('first_release_date') }}                    as first_release_date,
        {{ to_int('release_decade', 4) }}                          as release_decade,
        {{ to_int('release_month', 2) }}                           as release_month,
        {{ clean_text('release_weekday') }}                        as release_weekday,

        {{ to_dec('imdb_rating', 4, 2) }}                          as imdb_rating,
        {{ to_int('imdb_votes', 18, 0) }}                          as imdb_votes,
        {{ to_int('metascore', 3) }}                               as metascore,
        {{ to_int('top_rated_rank') }}                             as top_rated_rank,
        {{ to_json_array('rating_histogram') }}                    as rating_histogram,
        {{ to_int('user_reviews_count', 12, 0) }}                  as user_reviews_count,
        {{ to_int('critic_reviews_count', 12, 0) }}                as critic_reviews_count,

        {{ to_int('budget_amount', 38) }}                          as budget_amount,
        {{ clean_text('budget_currency', 'upper') }}               as budget_currency,
        {{ to_int('gross_us_canada_amount', 38) }}                 as gross_us_canada_amount,
        {{ clean_text('gross_us_canada_currency', 'upper') }}      as gross_us_canada_currency,
        {{ to_int('gross_worldwide_amount', 38) }}                 as gross_worldwide_amount,
        {{ clean_text('gross_worldwide_currency', 'upper') }}      as gross_worldwide_currency,
        {{ to_int('opening_weekend_us_canada_amount', 38) }}       as opening_weekend_us_canada_amount,
        {{ clean_text('opening_weekend_us_canada_currency', 'upper') }} as opening_weekend_us_canada_currency,
        {{ to_iso_date('opening_weekend_end_date') }}              as opening_weekend_end_date,
        {{ to_int('gross_minus_budget', 38) }}                     as gross_minus_budget,
        {{ to_dec('gross_to_budget_ratio', 18, 4) }}               as gross_to_budget_ratio,
        {{ clean_text('gross_comparison_currency', 'upper') }}     as gross_comparison_currency,

        {{ to_int('award_wins', 10, 0) }}                          as award_wins,
        {{ to_int('award_nominations', 10, 0) }}                   as award_nominations,
        {{ clean_text('prestigious_award_name') }}                 as prestigious_award_name,
        {{ to_int('prestigious_award_wins', 10, 0) }}              as prestigious_award_wins,
        {{ to_int('prestigious_award_nominations', 10, 0) }}       as prestigious_award_nominations,

        {{ to_json_array('genres') }}                              as genres,
        {{ to_json_array('interests') }}                           as interests,
        {{ to_json_array('keywords') }}                            as keywords,
        {{ to_int('keywords_total', 10, 0) }}                      as keywords_total,
        {{ to_json_array('countries_of_origin') }}                 as countries_of_origin,
        {{ to_json_array('languages') }}                           as languages,
        {{ to_json_array('production_companies') }}                as production_companies,
        {{ to_json_array('filming_locations') }}                   as filming_locations,
        {{ to_int('filming_locations_total', 10, 0) }}             as filming_locations_total,
        {{ to_int('genre_count', 6, 0) }}                          as genre_count,
        {{ to_int('country_count', 6, 0) }}                        as country_count,
        {{ to_int('language_count', 6, 0) }}                       as language_count,
        {{ to_int('cast_count', 10, 0) }}                          as cast_count,

        {{ to_json_array('similar_movie_ids') }}                   as similar_movie_ids,
        {{ to_json_array('similar_movie_titles') }}                as similar_movie_titles,
        {{ clean_text('similar_movies_status', 'lower') }}         as similar_movies_status,

        {{ clean_text('sex_nudity_severity', 'lower') }}           as sex_nudity_severity,
        {{ clean_text('violence_gore_severity', 'lower') }}        as violence_gore_severity,
        {{ clean_text('profanity_severity', 'lower') }}            as profanity_severity,
        {{ clean_text('alcohol_drugs_smoking_severity', 'lower') }} as alcohol_drugs_smoking_severity,
        {{ clean_text('frightening_intense_scenes_severity', 'lower') }} as frightening_intense_scenes_severity,
        {{ to_json_array('certificates_by_country') }}             as certificates_by_country,
        {{ to_int('certificates_total', 10, 0) }}                  as certificates_total,

        {{ to_json_array('directors') }}                           as directors,
        {{ to_json_array('directors_ids') }}                       as directors_ids,
        {{ to_json_array('writers') }}                             as writers,
        {{ to_json_array('writers_ids') }}                         as writers_ids,
        -- Quote Bronze "CAST" (reserved SQL keyword) and expose as cast_names
        {{ to_json_array('"CAST"') }}                              as cast_names,
        {{ to_json_array('cast_ids') }}                            as cast_ids,
        {{ to_json_array('cast_characters') }}                     as cast_characters,
        {{ to_int('cast_total', 10, 0) }}                          as cast_total,
        {{ to_json_array('producers') }}                           as producers,
        {{ to_json_array('producers_ids') }}                       as producers_ids,
        {{ to_json_array('composers') }}                           as composers,
        {{ to_json_array('composers_ids') }}                       as composers_ids,
        {{ to_json_array('cinematographers') }}                    as cinematographers,
        {{ to_json_array('cinematographers_ids') }}                as cinematographers_ids,
        {{ to_json_array('editors') }}                             as editors,
        {{ to_json_array('editors_ids') }}                         as editors_ids,
        {{ to_json_array('casting_directors') }}                   as casting_directors,
        {{ to_json_array('casting_directors_ids') }}               as casting_directors_ids,
        {{ to_json_array('production_designers') }}                as production_designers,
        {{ to_json_array('production_designers_ids') }}            as production_designers_ids,
        {{ to_json_array('costume_designers') }}                   as costume_designers,
        {{ to_json_array('costume_designers_ids') }}               as costume_designers_ids,
        {{ to_json_array('credits_incomplete') }}                  as credits_incomplete,

        {{ to_json_array('release_dates') }}                       as release_dates,
        {{ to_int('release_dates_total', 10, 0) }}                 as release_dates_total,
        {{ to_json_array('akas') }}                                as akas,
        {{ to_int('akas_total', 10, 0) }}                          as akas_total,
        {{ clean_text('release_info_complete', 'lower') }}         as release_info_complete,
        try_to_timestamp_tz({{ clean_text('scraped_at') }})        as scraped_at,
        {{ clean_text('file_name') }}                              as source_file_name
    from deduped

)

select
    *,
    (imdb_rating is not null)                                      as has_imdb_rating,
    (metascore is not null)                                        as has_metascore,
    (gross_worldwide_amount is not null)                           as has_worldwide_gross,
    (budget_amount is not null)                                    as has_budget,
    (
        upper(prestigious_award_name) = 'OSCAR'
        and (prestigious_award_wins > 0 or prestigious_award_nominations > 0)
    )                                                              as is_oscar_nominee,
    (
        upper(prestigious_award_name) = 'OSCAR'
        and prestigious_award_wins > 0
    )                                                              as is_oscar_winner,
    current_timestamp()                                            as silver_loaded_at
from typed
