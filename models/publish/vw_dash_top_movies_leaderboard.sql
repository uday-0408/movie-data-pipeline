with explorer as (

    select * from {{ ref('vw_dash_movie_explorer') }}

),

rating_stats as (

    select
        avg(imdb_rating) as global_avg_rating,
        25000            as min_votes_threshold
    from {{ ref('fact_movie_performance') }}
    where imdb_rating is not null

)

select
    e.imdb_id,
    e.title,
    e.release_year,
    e.decade_label,
    e.primary_genre,
    e.primary_director,
    e.primary_studio,
    e.certificate,
    e.imdb_rating,
    e.imdb_votes,
    -- IMDb Bayesian weighted score: (v/(v+m))*R + (m/(v+m))*C
    round(
        (e.imdb_votes / nullif(e.imdb_votes + rs.min_votes_threshold, 0)) * e.imdb_rating
        + (rs.min_votes_threshold / nullif(e.imdb_votes + rs.min_votes_threshold, 0)) * rs.global_avg_rating,
        3
    ) as weighted_imdb_score,
    e.metascore,
    e.gross_worldwide_usd,
    e.budget_usd,
    e.gross_to_budget_ratio,
    e.award_wins,
    e.prestigious_award_name,
    e.prestigious_award_wins,
    e.is_oscar_winner,
    e.poster_url,
    e.imdb_url,
    rank() over (order by e.gross_worldwide_usd desc nulls last) as rank_worldwide_gross_usd,
    rank() over (
        order by
            case when e.imdb_votes >= 25000 then e.imdb_rating end desc nulls last,
            e.imdb_votes desc
    ) as rank_highest_rated_25k_votes
from explorer e
cross join rating_stats rs
