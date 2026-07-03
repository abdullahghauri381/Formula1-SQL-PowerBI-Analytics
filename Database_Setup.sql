CREATE DATABASE f1_analytics;
USE f1_analytics;
CREATE TABLE drivers (
    driver_id VARCHAR(100) PRIMARY KEY,
    code VARCHAR(10),
    number VARCHAR(10), -- Using VARCHAR because early historical drivers didn't have permanent numbers (blank cells)
    given_name VARCHAR(100),
    family_name VARCHAR(100),
    dob DATE,
    nationality VARCHAR(50),
    url VARCHAR(255)
);

CREATE TABLE constructors (
    constructor_id VARCHAR(100) PRIMARY KEY,
    name VARCHAR(100),
    nationality VARCHAR(50),
    url VARCHAR(255)
);

-- Stream drivers natively from the secure directory
USE f1_analytics;

-- 1. Empty out the failed drivers table completely
TRUNCATE TABLE drivers;

-- 2. Run the smart import script
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/drivers.csv'
INTO TABLE drivers
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(driver_id, code, number, given_name, family_name, @v_dob, nationality, url)
SET dob = IF(@v_dob = '', NULL, STR_TO_DATE(@v_dob, '%Y-%m-%d'));

-- Stream constructors natively from the secure directory
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/constructors.csv'
INTO TABLE constructors
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 1. Create the Circuits Table
CREATE TABLE circuits (
    circuit_id VARCHAR(100) PRIMARY KEY,
    name VARCHAR(150),
    locality VARCHAR(100),
    country VARCHAR(100),
    lat DECIMAL(9,6),   -- Using DECIMAL for high-precision GPS coordinates
    `long` DECIMAL(9,6), -- Long is wrapped in backticks because it is a reserved keyword in MySQL
    url VARCHAR(255)
);

-- 2. Stream circuits.csv
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/circuits.csv'
INTO TABLE circuits
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 3. Create the Races Table
CREATE TABLE races (
    season INT,
    round INT,
    race_name VARCHAR(150),
    `date` DATE,         -- Date is a reserved keyword, so we wrap it in backticks
    `time` VARCHAR(20),  -- Storing time as text for now since older eras have blank race times
    circuit_id VARCHAR(100),
    circuit_name VARCHAR(150),
    locality VARCHAR(100),
    country VARCHAR(100),
    lat DECIMAL(9,6),
    `long` DECIMAL(9,6),
    url VARCHAR(255),
    PRIMARY KEY (season, round) -- Combined composite primary key because round 1 happens every single year
);

-- 4. Stream races.csv
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/races.csv'
INTO TABLE races
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 1. Create the Central Fact Table
CREATE TABLE results (
    season INT,
    round INT,
    race_name VARCHAR(150),
    `date` DATE,
    driver_id VARCHAR(100),
    driver_code VARCHAR(10),
    driver_number VARCHAR(10),
    driver_name VARCHAR(150),
    driver_nationality VARCHAR(50),
    driver_dob DATE,
    constructor_id VARCHAR(100),
    constructor_name VARCHAR(150),
    constructor_nationality VARCHAR(50),
    grid INT,
    position INT,          -- We will read this as text initially or handle blanks carefully
    position_text VARCHAR(10),
    points DECIMAL(5,2),   -- Decimal because F1 occasionally awards half-points!
    laps INT,
    status VARCHAR(100),
    time_text VARCHAR(50),
    time_millis INT,
    fastest_lap_rank INT,
    fastest_lap VARCHAR(50),
    fastest_lap_speed VARCHAR(50)
);

-- 2. Stream results.csv natively from your secure directory
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/results.csv'
INTO TABLE results
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(season, round, race_name, @v_date, driver_id, driver_code, driver_number, driver_name, driver_nationality, @v_driver_dob, constructor_id, constructor_name, constructor_nationality, grid, @v_position, position_text, points, laps, status, time_text, @v_time_millis, @v_fastest_lap_rank, fastest_lap, fastest_lap_speed)
SET 
    `date` = IF(@v_date = '', NULL, STR_TO_DATE(@v_date, '%Y-%m-%d')),
    driver_dob = IF(@v_driver_dob = '', NULL, STR_TO_DATE(@v_driver_dob, '%Y-%m-%d')),
    position = IF(@v_position = '' OR @v_position = 'R' OR @v_position = 'W' OR @v_position = 'D', NULL, @v_position),
    time_millis = IF(@v_time_millis = '', NULL, @v_time_millis),
    fastest_lap_rank = IF(@v_fastest_lap_rank = '', NULL, @v_fastest_lap_rank);

-- 1. Create Driver Standings Table
CREATE TABLE driver_standings (
    season INT,
    position INT,
    points DECIMAL(5,2),
    wins INT,
    driver_id VARCHAR(100),
    driver_name VARCHAR(150),
    driver_nationality VARCHAR(50),
    constructor VARCHAR(150)
);

-- 1. Clear out the failed driver standings data
TRUNCATE TABLE driver_standings;

-- 2. Run the smart import with variable interception
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/driver_standings.csv'
INTO TABLE driver_standings
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(season, @v_position, points, wins, driver_id, driver_name, driver_nationality, constructor)
SET position = IF(@v_position = '' OR @v_position = '\r' OR @v_position = '\n', NULL, @v_position);

-- 3. Create Constructor Standings Table
CREATE TABLE constructor_standings (
    season INT,
    position VARCHAR(10), -- Using VARCHAR because some early teams didn't get ranked (blank positions)
    points DECIMAL(5,2),
    wins INT,
    constructor_id VARCHAR(100),
    constructor_name VARCHAR(150),
    nationality VARCHAR(50)
);

-- 4. Stream constructor_standings.csv
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/constructor_standings.csv'
INTO TABLE constructor_standings
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(season, @v_position, points, wins, constructor_id, constructor_name, nationality)
SET position = IF(@v_position = '', NULL, @v_position);

-- 1. Create the Seasons Table
CREATE TABLE seasons (
    season INT PRIMARY KEY,
    url VARCHAR(255)
);

-- 2. Stream seasons.csv from your secure folder
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/seasons.csv'
INTO TABLE seasons
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SHOW VARIABLES LIKE 'secure_file_priv';


select * from drivers;
select count(*) from drivers;
select * from constructors;
select count(*) from constructors;
select * from circuits;
select count(*) from circuits;
select * from races;
select count(*) from races;
select * from results;
select count(*) from results;
select * from constructor_standings ;
select count(*) from constructor_standings;
select * from driver_standings ;
select count(*) from driver_standings ;
select * from seasons ;
select count(*) from seasons ;
