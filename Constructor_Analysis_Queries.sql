SELECT 
    c.name AS constructor_name,
    c.nationality AS constructor_country,
    COUNT(*) AS total_race_wins
FROM 
    results r
INNER JOIN 
    constructors c ON r.constructor_id = c.constructor_id
WHERE 
    r.position = 1
GROUP BY 
    c.name, 
    c.nationality
ORDER BY 
    total_race_wins DESC;
    
    
    SELECT 
    rc.circuit_name AS track_name,
    r.driver_name AS driver_name,
    COUNT(*) AS total_wins_at_track
FROM 
    results r
INNER JOIN 
    races rc ON r.season = rc.season AND r.round = rc.round
WHERE 
    r.position = 1
GROUP BY 
    rc.circuit_name, 
    r.driver_name
ORDER BY 
    total_wins_at_track DESC
    LIMIT 10; -- This keeps our focus on the top 10 most dominant driver-track combinations in history

SELECT 
    c.name AS constructor_name,
    rc.country AS race_country,
    COUNT(*) AS total_race_entries,
    SUM(CASE WHEN r.position = 1 THEN 1 ELSE 0 END) AS total_victories,
    SUM(CASE WHEN r.status NOT LIKE 'Finished' AND r.status NOT LIKE '+% Lap%' THEN 1 ELSE 0 END) AS total_failures_or_retirements
FROM 
    results r
INNER JOIN 
    constructors c ON r.constructor_id = c.constructor_id
INNER JOIN 
    races rc ON r.season = rc.season AND r.round = rc.round
GROUP BY 
    c.name, 
    rc.country
ORDER BY 
    total_victories DESC, 
    total_failures_or_retirements DESC
LIMIT 10;