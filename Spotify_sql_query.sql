-- create table
DROP TABLE IF EXISTS spotify;
CREATE TABLE spotify (
    artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(80),
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    duration_min FLOAT,
    title VARCHAR(255),
    channel VARCHAR(255),
    views FLOAT,
    likes BIGINT,
    comments BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    stream BIGINT,
    energy_liveness FLOAT,
    most_played_on VARCHAR(50)
);

--Q1 Retrieve the names of all tracks that have more than 2 billion streams

SELECT * FROM spotify
WHERE stream > 2000000000

--Q2 List all albums along with their respective artists

SELECT DISTINCT album,
		artist
FROM spotify;

--Q3 Get the total number of comments for tracks where licensed = TRUE.

SELECT SUM(comments) as total
		FROM spotify
WHERE licensed = 'true';

--Q4 Find all tracks that belong to the album type single.

SELECT artist, 
		track, 
		album_type 
FROM spotify 
WHERE album_type = 'single';

--Q5 Count the total number of tracks by each artist

SELECT artist,
		COUNT(track) as total_tracks
FROM spotify
GROUP BY artist
ORDER BY total_tracks DESC;


--Q6 Calculate the average danceability of tracks in each album.

SELECT album,
		ROUND(AVG(danceability)::numeric,3) AS avg_danceability -- Rounded to three decimal places for uniformity
FROM spotify
GROUP BY 1
ORDER BY 2 DESC;

--Q7 Find the top 5 tracks with the highest energy values

SELECT Artist,
       Track, 
	   Album, 
	   Energy
FROM spotify
ORDER BY Energy DESC
LIMIT 5;

--Q8 List all tracks along with their views and likes where official_video = TRUE

SELECT  track,
	   SUM(views) AS total_views,
	   SUM(likes) AS total_likes
FROM spotify
WHERE official_video = 'TRUE'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;

--Q9 For each album, calculate the total views of all associated tracks

SELECT album,
		track,
		SUM(views) AS total_views
FROM spotify
GROUP BY 1,2
ORDER BY 3 DESC
LIMIT 10;

--Q10 Retrieve the track names that have been streamed on Spotify more than YouTube.

SELECT * FROM 

(SELECT 
		track,
		COALESCE (SUM (CASE WHEN most_played_on = 'Youtube' THEN stream END),0) streamed_on_youtube,
		COALESCE (SUM (CASE WHEN most_played_on = 'Spotify' THEN stream END),0) streamed_on_spotify
FROM spotify
GROUP BY 1
) as t1

WHERE streamed_on_spotify > streamed_on_youtube
 AND  streamed_on_youtube <> 0 ;


--Q11 Find the top 3 most-viewed tracks for each artist using window functions.

SELECT artist, track, views
FROM (
    SELECT
        artist,
        track,
        views,
        DENSE_RANK() OVER (PARTITION BY artist ORDER BY views DESC) AS rnk
    FROM spotify
) AS ranked
WHERE rnk <= 3
ORDER BY artist, rnk;

--Q12 Write a query to find tracks where the liveness score is above the average

SELECT track, 
       artist, 
	   liveness
FROM spotify
WHERE liveness > (SELECT AVG(liveness) 
FROM spotify)
ORDER BY liveness DESC; 


--Q13 Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album

WITH energy_range AS (
    SELECT
        album,
        MAX(energy) AS max_energy,
        MIN(energy) AS min_energy
    FROM spotify
    GROUP BY 1
)
SELECT
    album,
    max_energy,
    min_energy,
    max_energy - min_energy AS energy_difference
FROM energy_range
ORDER BY energy_difference DESC;


--Q14 Find tracks where the energy-to-liveness ratio is greater than 1.2

SELECT 
     track, 
	 artist, 
	 energy, 
	 liveness,
     energy / liveness AS energy_liveness_ratio
FROM spotify
WHERE liveness <> 0
  AND energy / liveness > 1.2
ORDER BY energy_liveness_ratio DESC;

--Q15 Calculate the cumulative sum of likes for tracks ordered by the number of views, using window functions

SELECT
    track,
    artist,
    views,
    likes,
    SUM(likes) OVER (ORDER BY views ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_likes
FROM spotify
ORDER BY views DESC;

CREATE INDEX idx_artist ON spotify_tracks(artist);

CREATE INDEX idx_spotify_track
ON spotify (Track);

