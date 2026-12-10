with bronze_stats as (

    select
        count(*)                       as bronze_total_rows,
        count(distinct trim(imdb_id))  as bronze_unique_imdb_ids
    from {{ source('bronze', 'merged_movies_data') }}

),

silver_stats as (

    select
        count(*)                                                as silver_total_rows,
        count_if(has_imdb_rating)                               as rows_with_imdb_rating,
        count_if(has_metascore)                                 as rows_with_metascore,
        count_if(has_worldwide_gross)                           as rows_with_worldwide_gross,
        count_if(has_budget)                                    as rows_with_budget,
        count_if(genres is null and genre_count > 0)            as genres_json_parse_issues
    from {{ ref('stg_movies') }}

)

select
    b.bronze_total_rows,
    b.bronze_unique_imdb_ids,
    s.silver_total_rows,
    b.bronze_total_rows - s.silver_total_rows                  as duplicate_rows_removed,
    s.rows_with_imdb_rating,
    s.rows_with_metascore,
    s.rows_with_worldwide_gross,
    s.rows_with_budget,
    s.genres_json_parse_issues,
    (select count(*) from {{ ref('int_movie_genres') }})       as silver_genre_rows,
    (select count(*) from {{ ref('int_movie_credits') }})      as silver_credit_rows,
    current_timestamp()                                        as audited_at
from bronze_stats b
cross join silver_stats s
