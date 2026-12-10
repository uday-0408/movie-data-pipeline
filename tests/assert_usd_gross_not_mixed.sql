-- Fails if any non-USD gross/budget leaks into USD-isolated fact columns
select imdb_id, gross_worldwide_currency, gross_worldwide_usd, budget_currency, budget_usd
from {{ ref('fact_movie_performance') }}
where (gross_worldwide_usd is not null and coalesce(gross_worldwide_currency, '') != 'USD')
   or (budget_usd is not null and coalesce(budget_currency, '') != 'USD')
