with source as (

    select * from {{ source('bronze', 'merged_movies_data') }}
    where nullif(trim(imdb_id), '') is not null

),

deduped as (

    -- tt0061876 appears in both 1967 and 1987 CSVs; keep the latest scrape
    select *
    from source
    qualify row_number() over (
        partition by trim(imdb_id)
        order by
            try_to_timestamp_tz(nullif(trim(scraped_at), '')) desc nulls last,
            try_to_number(nullif(trim(search_year), ''), 4, 0) desc nulls last
    ) = 1

),

typed as (

    select
        trim(imdb_id)                                                            as imdb_id,
        try_to_number(nullif(trim(search_year), ''), 4, 0)                       as search_year,
        try_to_number(nullif(trim(listing_rank), ''), 10, 0)                     as listing_rank,
        nullif(trim(listing_title), '')                                          as listing_title,

        nullif(trim(title), '')                                                  as title,
        nullif(trim(original_title), '')                                         as original_title,
        lower(nullif(trim(title_type), ''))                                      as title_type,
        try_to_number(nullif(trim(release_year), ''), 4, 0)                      as release_year,
        try_to_boolean(nullif(trim(is_adult), ''))                               as is_adult,
        lower(nullif(trim(production_status), ''))                               as production_status,
        nullif(trim(plot), '')                                                   as plot,
        nullif(trim(poster_url), '')                                             as poster_url,
        nullif(trim(certificate), '')                                            as certificate,
        try_to_number(nullif(trim(runtime_seconds), ''), 12, 0)                  as runtime_seconds,
        try_to_decimal(nullif(trim(runtime_minutes), ''), 10, 1)                 as runtime_minutes,

        nullif(trim(release_date), '')                                           as release_date_raw,
        {{ parse_partial_date('release_date') }}                                 as release_date_parsed,
        lower(nullif(trim(release_date_precision), ''))                          as release_date_precision,
        nullif(trim(release_date_country), '')                                   as release_date_country,
        try_to_date(nullif(trim(first_release_date), ''), 'YYYY-MM-DD')          as first_release_date,
        try_to_number(nullif(trim(release_decade), ''), 4, 0)                    as release_decade,
        try_to_number(nullif(trim(release_month), ''), 2, 0)                     as release_month,
        nullif(trim(release_weekday), '')                                        as release_weekday,

        try_to_decimal(nullif(trim(imdb_rating), ''), 4, 2)                      as imdb_rating,
        coalesce(try_to_number(nullif(trim(imdb_votes), ''), 18, 0), 0)          as imdb_votes,
        try_to_number(nullif(trim(metascore), ''), 3, 0)                         as metascore,
        try_to_number(nullif(trim(top_rated_rank), ''), 10, 0)                   as top_rated_rank,
        as_array(try_parse_json(nullif(trim(rating_histogram), '')))             as rating_histogram,
        coalesce(try_to_number(nullif(trim(user_reviews_count), ''), 12, 0), 0)  as user_reviews_count,
        coalesce(try_to_number(nullif(trim(critic_reviews_count), ''), 12, 0), 0) as critic_reviews_count,

        try_to_number(nullif(trim(budget_amount), ''), 38, 0)                    as budget_amount,
        upper(nullif(trim(budget_currency), ''))                                 as budget_currency,
        try_to_number(nullif(trim(gross_us_canada_amount), ''), 38, 0)           as gross_us_canada_amount,
        upper(nullif(trim(gross_us_canada_currency), ''))                        as gross_us_canada_currency,
        try_to_number(nullif(trim(gross_worldwide_amount), ''), 38, 0)           as gross_worldwide_amount,
        upper(nullif(trim(gross_worldwide_currency), ''))                        as gross_worldwide_currency,
        try_to_number(nullif(trim(opening_weekend_us_canada_amount), ''), 38, 0) as opening_weekend_us_canada_amount,
        upper(nullif(trim(opening_weekend_us_canada_currency), ''))              as opening_weekend_us_canada_currency,
        try_to_date(nullif(trim(opening_weekend_end_date), ''), 'YYYY-MM-DD')    as opening_weekend_end_date,
        try_to_number(nullif(trim(gross_minus_budget), ''), 38, 0)               as gross_minus_budget,
        try_to_decimal(nullif(trim(gross_to_budget_ratio), ''), 18, 4)           as gross_to_budget_ratio,
        upper(nullif(trim(gross_comparison_currency), ''))                       as gross_comparison_currency,

        coalesce(try_to_number(nullif(trim(award_wins), ''), 10, 0), 0)          as award_wins,
        coalesce(try_to_number(nullif(trim(award_nominations), ''), 10, 0), 0)   as award_nominations,
        nullif(trim(prestigious_award_name), '')                                 as prestigious_award_name,
        coalesce(try_to_number(nullif(trim(prestigious_award_wins), ''), 10, 0), 0) as prestigious_award_wins,
        coalesce(try_to_number(nullif(trim(prestigious_award_nominations), ''), 10, 0), 0) as prestigious_award_nominations,

        as_array(try_parse_json(nullif(trim(genres), '')))                       as genres,
        as_array(try_parse_json(nullif(trim(interests), '')))                    as interests,
        as_array(try_parse_json(nullif(trim(keywords), '')))                     as keywords,
        coalesce(try_to_number(nullif(trim(keywords_total), ''), 10, 0), 0)      as keywords_total,
        as_array(try_parse_json(nullif(trim(countries_of_origin), '')))          as countries_of_origin,
        as_array(try_parse_json(nullif(trim(languages), '')))                    as languages,
        as_array(try_parse_json(nullif(trim(production_companies), '')))         as production_companies,
        as_array(try_parse_json(nullif(trim(filming_locations), '')))            as filming_locations,
        coalesce(try_to_number(nullif(trim(filming_locations_total), ''), 10, 0), 0) as filming_locations_total,
        coalesce(try_to_number(nullif(trim(genre_count), ''), 6, 0), 0)          as genre_count,
        coalesce(try_to_number(nullif(trim(country_count), ''), 6, 0), 0)        as country_count,
        coalesce(try_to_number(nullif(trim(language_count), ''), 6, 0), 0)       as language_count,
        coalesce(try_to_number(nullif(trim(cast_count), ''), 10, 0), 0)          as cast_count,

        as_array(try_parse_json(nullif(trim(similar_movie_ids), '')))            as similar_movie_ids,
        as_array(try_parse_json(nullif(trim(similar_movie_titles), '')))         as similar_movie_titles,
        lower(nullif(trim(similar_movies_status), ''))                           as similar_movies_status,

        lower(nullif(trim(sex_nudity_severity), ''))                             as sex_nudity_severity,
        lower(nullif(trim(violence_gore_severity), ''))                          as violence_gore_severity,
        lower(nullif(trim(profanity_severity), ''))                              as profanity_severity,
        lower(nullif(trim(alcohol_drugs_smoking_severity), ''))                  as alcohol_drugs_smoking_severity,
        lower(nullif(trim(frightening_intense_scenes_severity), ''))             as frightening_intense_scenes_severity,
        as_array(try_parse_json(nullif(trim(certificates_by_country), '')))      as certificates_by_country,
        coalesce(try_to_number(nullif(trim(certificates_total), ''), 10, 0), 0)  as certificates_total,

        as_array(try_parse_json(nullif(trim(directors), '')))                    as directors,
        as_array(try_parse_json(nullif(trim(directors_ids), '')))                as directors_ids,
        as_array(try_parse_json(nullif(trim(writers), '')))                      as writers,
        as_array(try_parse_json(nullif(trim(writers_ids), '')))                  as writers_ids,
        -- Quote Bronze "CAST" (reserved SQL keyword) and expose as cast_names
        as_array(try_parse_json(nullif(trim("CAST"), '')))                       as cast_names,
        as_array(try_parse_json(nullif(trim(cast_ids), '')))                     as cast_ids,
        as_array(try_parse_json(nullif(trim(cast_characters), '')))              as cast_characters,
        coalesce(try_to_number(nullif(trim(cast_total), ''), 10, 0), 0)          as cast_total,
        as_array(try_parse_json(nullif(trim(producers), '')))                    as producers,
        as_array(try_parse_json(nullif(trim(producers_ids), '')))                as producers_ids,
        as_array(try_parse_json(nullif(trim(composers), '')))                    as composers,
        as_array(try_parse_json(nullif(trim(composers_ids), '')))                as composers_ids,
        as_array(try_parse_json(nullif(trim(cinematographers), '')))             as cinematographers,
        as_array(try_parse_json(nullif(trim(cinematographers_ids), '')))         as cinematographers_ids,
        as_array(try_parse_json(nullif(trim(editors), '')))                      as editors,
        as_array(try_parse_json(nullif(trim(editors_ids), '')))                  as editors_ids,
        as_array(try_parse_json(nullif(trim(casting_directors), '')))            as casting_directors,
        as_array(try_parse_json(nullif(trim(casting_directors_ids), '')))        as casting_directors_ids,
        as_array(try_parse_json(nullif(trim(production_designers), '')))         as production_designers,
        as_array(try_parse_json(nullif(trim(production_designers_ids), '')))     as production_designers_ids,
        as_array(try_parse_json(nullif(trim(costume_designers), '')))            as costume_designers,
        as_array(try_parse_json(nullif(trim(costume_designers_ids), '')))        as costume_designers_ids,
        as_array(try_parse_json(nullif(trim(credits_incomplete), '')))           as credits_incomplete,

        as_array(try_parse_json(nullif(trim(release_dates), '')))                as release_dates,
        coalesce(try_to_number(nullif(trim(release_dates_total), ''), 10, 0), 0) as release_dates_total,
        as_array(try_parse_json(nullif(trim(akas), '')))                         as akas,
        coalesce(try_to_number(nullif(trim(akas_total), ''), 10, 0), 0)          as akas_total,
        lower(nullif(trim(release_info_complete), ''))                           as release_info_complete,
        try_to_timestamp_tz(nullif(trim(scraped_at), ''))                        as scraped_at,
        nullif(trim(file_name), '')                                              as source_file_name,

        try_to_decimal(nullif(trim(imdb_rating), ''), 4, 2) is not null          as has_imdb_rating,
        try_to_number(nullif(trim(metascore), ''), 3, 0) is not null             as has_metascore,
        try_to_number(nullif(trim(gross_worldwide_amount), ''), 38, 0) is not null as has_worldwide_gross,
        try_to_number(nullif(trim(budget_amount), ''), 38, 0) is not null        as has_budget,
        (
            upper(nullif(trim(prestigious_award_name), '')) = 'OSCAR'
            and (
                coalesce(try_to_number(nullif(trim(prestigious_award_wins), ''), 10, 0), 0) > 0
                or coalesce(try_to_number(nullif(trim(prestigious_award_nominations), ''), 10, 0), 0) > 0
            )
        )                                                                        as is_oscar_nominee,
        (
            upper(nullif(trim(prestigious_award_name), '')) = 'OSCAR'
            and coalesce(try_to_number(nullif(trim(prestigious_award_wins), ''), 10, 0), 0) > 0
        )                                                                        as is_oscar_winner,
        current_timestamp()                                                      as silver_loaded_at
    from deduped

)

select * from typed
