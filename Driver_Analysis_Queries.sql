select * from results where position =1;

SELECT driver_name
FROM results 
WHERE position = 1
GROUP BY driver_name;

SELECT driver_name, COUNT(*) AS total_wins
FROM results 
WHERE position = 1
GROUP BY driver_name;

SELECT driver_name, COUNT(*) AS total_wins
FROM results 
WHERE position = 1
GROUP BY driver_name
ORDER BY total_wins DESC;

SELECT 
    season,
    driver_name, 
    COUNT(*) AS wins_in_season
FROM 
    results
WHERE 
    position = 1
GROUP BY 
    season, 
    driver_name
ORDER BY 
    wins_in_season DESC, 
    season DESC;

select * from results order by wins desc;