with movies as (

    select * from {{ ref('stg_movies') }}

),

genre_agg as (

    select
        imdb_id,
        max(case when genre_order = 1 then genre end)               as primary_genre,
        listagg(genre, ', ') within group (order by genre_order)    as all_genres
    from {{ ref('int_movie_genres') }}
    group by imdb_id

),

country_agg as (

    select
        imdb_id,
        max(case when country_order = 1 then country_name end)              as primary_country,
        listagg(country_name, ', ') within group (order by country_order)   as all_countries
    from {{ ref('int_movie_countries') }}
    group by imdb_id

),

lang_agg as (

    select
        imdb_id,
        max(case when language_order = 1 then language_name end)            as primary_language,
        listagg(language_name, ', ') within group (order by language_order) as all_languages
    from {{ ref('int_movie_languages') }}
    group by imdb_id

),

dir_agg as (

    select
        imdb_id,
        max(case when credit_order = 1 then person_name end) as primary_director
    from {{ ref('int_movie_credits') }}
    where role_type = 'DIRECTOR'
    group by imdb_id

),

cast_agg as (

    select
        imdb_id,
        listagg(person_name, ', ') within group (order by credit_order) as top_3_cast
    from {{ ref('int_movie_credits') }}
    where role_type = 'CAST'
      and credit_order <= 3
    group by imdb_id

),

studio_agg as (

    select
        imdb_id,
        max(case when company_order = 1 then company_name end) as primary_studio
    from {{ ref('int_movie_production_companies') }}
    group by imdb_id

),

sev_scored as (

    select
        imdb_id,
        greatest(
            coalesce(decode(sex_nudity_severity, 'none', 0, 'mild', 1, 'moderate', 2, 'severe', 3), -1),
            coalesce(decode(violence_gore_severity, 'none', 0, 'mild', 1, 'moderate', 2, 'severe', 3), -1),
            coalesce(decode(profanity_severity, 'none', 0, 'mild', 1, 'moderate', 2, 'severe', 3), -1),
            coalesce(decode(alcohol_drugs_smoking_severity, 'none', 0, 'mild', 1, 'moderate', 2, 'severe', 3), -1),
            coalesce(decode(frightening_intense_scenes_severity, 'none', 0, 'mild', 1, 'moderate', 2, 'severe', 3), -1)
        ) as max_score
    from movies

)

select
    m.imdb_id,
    m.title,
    m.original_title,
    m.title_type,
    m.production_status,
    m.is_adult,
    coalesce(m.release_year, m.search_year)                                       as release_year,
    coalesce(m.release_decade, floor(coalesce(m.release_year, m.search_year) / 10) * 10) as release_decade,
    m.release_month,
    m.release_weekday,
    m.first_release_date,
    m.certificate,
    m.poster_url,
    m.plot,

    g.primary_genre,
    g.all_genres,
    c.primary_country,
    c.all_countries,
    l.primary_language,
    l.all_languages,
    d.primary_director,
    s.primary_studio,
    ca.top_3_cast,

    case
        when m.runtime_minutes is null              then 'Unknown'
        when m.runtime_minutes < 90                 then 'Short (< 90m)'
        when m.runtime_minutes between 90 and 119.9 then 'Standard (90-119m)'
        when m.runtime_minutes between 120 and 149.9 then 'Long (120-149m)'
        else 'Epic (150m+)'
    end as runtime_bucket,

    case
        when m.imdb_rating is null then 'Unrated'
        when m.imdb_rating >= 8.0  then 'Acclaimed (8.0+)'
        when m.imdb_rating >= 7.0  then 'Good (7.0-7.9)'
        when m.imdb_rating >= 5.5  then 'Average (5.5-6.9)'
        else 'Low (< 5.5)'
    end as imdb_rating_tier,

    case
        when m.gross_to_budget_ratio is null then 'Unknown'
        when m.gross_to_budget_ratio >= 3.0  then 'Blockbuster ROI (3x+)'
        when m.gross_to_budget_ratio >= 1.0  then 'Profitable (1x-3x)'
        when m.gross_to_budget_ratio >= 0.0  then 'Break-Even / Modest (0-1x)'
        else 'Below Budget (< 0x)'
    end as roi_tier,

    m.sex_nudity_severity,
    m.violence_gore_severity,
    m.profanity_severity,
    m.alcohol_drugs_smoking_severity,
    m.frightening_intense_scenes_severity,
    nullif(sv.max_score, -1) as max_parental_severity_score,
    case nullif(sv.max_score, -1)
        when 0 then 'none'
        when 1 then 'mild'
        when 2 then 'moderate'
        when 3 then 'severe'
        else 'unknown'
    end as parental_intensity_tier,

    m.prestigious_award_name,
    m.is_oscar_nominee,
    m.is_oscar_winner,
    m.has_imdb_rating,
    m.has_metascore,
    m.has_worldwide_gross,
    m.has_budget
from movies m
left join genre_agg   g  on m.imdb_id = g.imdb_id
left join country_agg c  on m.imdb_id = c.imdb_id
left join lang_agg    l  on m.imdb_id = l.imdb_id
left join dir_agg     d  on m.imdb_id = d.imdb_id
left join cast_agg    ca on m.imdb_id = ca.imdb_id
left join studio_agg  s  on m.imdb_id = s.imdb_id
left join sev_scored  sv on m.imdb_id = sv.imdb_id
