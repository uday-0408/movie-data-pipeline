with movies as (

    select distinct coalesce(release_year, search_year) as release_year
    from {{ ref('stg_movies') }}
    where coalesce(release_year, search_year) is not null

)

select
    release_year,
    floor(release_year / 10) * 10                                   as release_decade,
    to_varchar(floor(release_year / 10) * 10) || 's'                as decade_label,
    case
        when release_year < 1930               then 'Silent & Early Sound (1920s)'
        when release_year between 1930 and 1959 then 'Golden Age of Hollywood (1930s-1950s)'
        when release_year between 1960 and 1979 then 'New Wave & New Hollywood (1960s-1970s)'
        when release_year between 1980 and 1999 then 'Blockbuster & Indie Boom (1980s-1990s)'
        when release_year between 2000 and 2019 then 'Digital & Franchise Era (2000s-2010s)'
        else 'Streaming & Modern Era (2020s+)'
    end                                                             as cinema_era,
    (release_year = 2026)                                           as is_partial_year
from movies
