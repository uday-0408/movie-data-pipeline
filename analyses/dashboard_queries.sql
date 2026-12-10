-- Ready-to-run BI tile queries using dbt ref() against the Publish layer

-- Tile 1: Executive Scorecard KPIs
select * from {{ ref('vw_dash_executive_kpis') }};

-- Tile 2: Annual Box Office (USD) & Average IMDb Rating Trend (1920-2026)
select
    release_year,
    decade_label,
    movie_count,
    round(total_worldwide_gross_usd / 1e9, 2) as worldwide_gross_billions_usd,
    avg_worldwide_gross_usd,
    avg_imdb_rating,
    avg_metascore,
    avg_runtime_minutes,
    is_partial_year
from {{ ref('vw_dash_yearly_trends') }}
order by release_year;

-- Tile 3: Top Genres Overall (Volume, Rating, USD Box Office, Oscars)
select
    genre,
    sum(movie_count) as total_movies,
    round(
        sum(case when avg_imdb_rating is not null then avg_imdb_rating * movie_count end)
        / nullif(sum(case when avg_imdb_rating is not null then movie_count end), 0),
        2
    ) as weighted_avg_rating,
    sum(total_worldwide_gross_usd) as total_worldwide_gross_usd,
    round(sum(total_worldwide_gross_usd) / nullif(sum(usd_gross_movie_count), 0), 0) as avg_usd_gross_per_film,
    sum(oscar_winning_films) as oscar_winning_films
from {{ ref('vw_dash_genre_performance') }}
group by genre
order by total_worldwide_gross_usd desc;

-- Tile 4: Top 25 Highest-Grossing Films Worldwide (USD)
select
    rank_worldwide_gross_usd as rank_num,
    title,
    release_year,
    primary_genre,
    primary_director,
    certificate,
    imdb_rating,
    metascore,
    budget_usd,
    gross_worldwide_usd,
    gross_to_budget_ratio,
    is_oscar_winner
from {{ ref('vw_dash_top_movies_leaderboard') }}
where gross_worldwide_usd is not null
order by gross_worldwide_usd desc
limit 25;

-- Tile 5: Top 25 Highest-Rated Films (Minimum 25,000 Votes)
select
    rank_highest_rated_25k_votes as rank_num,
    title,
    release_year,
    primary_genre,
    primary_director,
    imdb_rating,
    weighted_imdb_score,
    imdb_votes,
    metascore,
    gross_worldwide_usd,
    is_oscar_winner
from {{ ref('vw_dash_top_movies_leaderboard') }}
where imdb_votes >= 25000
order by imdb_rating desc, imdb_votes desc
limit 25;

-- Tile 6: Top 20 Directors by Total USD Worldwide Box Office (Min 5 Films)
select
    person_name as director,
    movie_count,
    avg_imdb_rating,
    avg_metascore,
    total_worldwide_gross_usd,
    avg_worldwide_gross_usd,
    oscar_winning_films,
    first_film_year,
    latest_film_year
from {{ ref('vw_dash_talent_leaderboard') }}
where role_type = 'DIRECTOR'
  and movie_count >= 5
order by total_worldwide_gross_usd desc
limit 20;

-- Tile 7: Top 20 Actors/Actresses by Box Office (Min 10 Films)
select
    person_name as actor,
    movie_count,
    lead_credit_movie_count,
    avg_imdb_rating,
    total_worldwide_gross_usd,
    oscar_winning_films
from {{ ref('vw_dash_talent_leaderboard') }}
where role_type = 'CAST'
  and movie_count >= 10
order by total_worldwide_gross_usd desc
limit 20;

-- Tile 8: Top 20 Production Studios by Worldwide USD Gross
select
    company_name as studio,
    movie_count,
    avg_imdb_rating,
    avg_metascore,
    total_worldwide_gross_usd,
    avg_worldwide_gross_usd,
    oscar_winning_films
from {{ ref('vw_dash_studio_performance') }}
where movie_count >= 10
order by total_worldwide_gross_usd desc
limit 20;

-- Tile 9: Top 15 Film-Producing Countries
select
    country_name,
    sum(movie_count)               as total_films,
    round(avg(avg_imdb_rating), 2) as avg_imdb_rating,
    sum(total_worldwide_gross_usd) as total_worldwide_gross_usd,
    sum(oscar_winning_films)       as oscar_winning_films
from {{ ref('vw_dash_country_stats') }}
group by country_name
order by total_films desc
limit 15;

-- Tile 10: Parental Severity & MPAA Certificate Performance
select
    certificate,
    parental_intensity_tier,
    movie_count,
    avg_imdb_rating,
    avg_metascore,
    avg_worldwide_gross_usd
from {{ ref('vw_dash_parental_and_certificates') }}
where certificate in ('G', 'PG', 'PG-13', 'R', 'NC-17', 'Not Rated', 'Approved')
order by certificate, parental_intensity_tier;

-- Tile 11: Seasonality - Best Release Months (USD, 2000+)
select
    release_month,
    count(*)                              as movie_count,
    round(avg(imdb_rating), 2)            as avg_imdb_rating,
    round(avg(gross_worldwide_usd), 0)    as avg_worldwide_gross_usd,
    sum(coalesce(gross_worldwide_usd, 0)) as total_worldwide_gross_usd
from {{ ref('vw_dash_movie_explorer') }}
where release_month is not null
  and release_year >= 2000
group by release_month
order by release_month;

-- Tile 12: Data Quality & Coverage Check
select * from {{ ref('vw_data_quality_audit') }};
select * from {{ ref('vw_dash_data_completeness') }};
