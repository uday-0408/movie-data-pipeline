-- Fails if deduplicated silver count differs from distinct non-null imdb_id count in bronze
with bronze as (
    select count(distinct trim(imdb_id)) as cnt
    from {{ source('bronze', 'merged_movies_data') }}
    where nullif(trim(imdb_id), '') is not null
),
silver as (
    select count(*) as cnt
    from {{ ref('stg_movies') }}
)
select bronze.cnt as bronze_unique_ids, silver.cnt as silver_rows
from bronze
cross join silver
where bronze.cnt != silver.cnt
