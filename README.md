# Spotify Advanced SQL Project and Query Optimization 

Project Category: Advanced
[Click Here to get Dataset](https://www.kaggle.com/datasets/sanjanchaudhari/spotify-dataset)

<img width="738" height="375" alt="images (1)" src="https://github.com/user-attachments/assets/d9c5fd1e-76f3-4295-924c-a4c81e7bb821" />


## Overview
This project involves analyzing a Spotify dataset with various attributes about tracks, albums, and artists using **SQL**. It covers an end-to-end process of normalizing a denormalized dataset, performing SQL queries of varying complexity. The primary goals of the project are to practice advanced SQL skills and generate valuable insights from the dataset.

```sql
-- create table
DROP TABLE IF EXISTS spotify;
CREATE TABLE spotify (
    artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(50),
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
```
## Project Steps

###  Data Exploration
Before diving into SQL, it’s important to understand the dataset thoroughly. The dataset contains attributes such as:
- `Artist`: The performer of the track.
- `Track`: The name of the song.
- `Album`: The album to which the track belongs.
- `Album_type`: The type of album (e.g., single or album).
- Various metrics such as `danceability`, `energy`, `loudness`, `tempo`, and more.

###  Querying the Data
After the data is inserted, various SQL queries can be written to explore and analyze the data to help progressively develop SQL proficiency.
  
###  Query Optimization
In advanced stages, the focus shifts to improving query performance. Some optimization strategies include:
- **Indexing**: Adding indexes on frequently queried columns.
- **Query Execution Plan**: Using `EXPLAIN ANALYZE` to review and refine query performance.
  
---

## SQL Questions

1. **Retrieve the names of all tracks that have more than 2 billion streams.**
```sql
SELECT * FROM spotify 
WHERE stream > 2000000000;
```

2. **List all albums along with their respective artists.**
```sql
SELECT DISTINCT album, -- Distinct because one album could have two artists.
		artist
FROM spotify;
```
3. **Get the total number of comments for tracks where `licensed = TRUE`.**
```sql
SELECT SUM(total_comments) as total
		FROM spotify
WHERE licensed = 'true';
```
4. **Find all tracks that belong to the album type `single`.**
```sql
SELECT artist, 
		track, 
		album_type 
FROM spotify 
WHERE album_type = 'single';
```
5. **Count the total number of tracks by each artist.**
```sql
SELECT artist,
		COUNT(track) as total_tracks
FROM spotify
GROUP BY artist
ORDER BY total_tracks ASC;
```

6. **Calculate the average danceability of tracks in each album.**
```sql
SELECT album,
		ROUND(AVG(danceability)::numeric,3) AS avg_danceability -- Rounded to three decimal places for uniformity
FROM spotify
GROUP BY 1
ORDER BY 2 DESC;
```

7. **Find the top 5 tracks with the highest energy values.**
```sql
SELECT Artist,
       Track, 
	   Album, 
	   Energy
FROM spotify
ORDER BY Energy DESC
LIMIT 5;
```
8. **List all tracks along with their views and likes where `official_video = TRUE`.**
```sql
SELECT  track,
	   SUM(views) AS total_views,
	   SUM(likes) AS total_likes
FROM spotify
WHERE official_video = 'TRUE'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;
```
9. **For each album, calculate the total views of all associated tracks.**
```sql
SELECT album,
		track,
		SUM(total_views)
FROM spotify
GROUP BY 1,2
ORDER BY 3 DESC
LIMIT 10;
```
10. **Retrieve the track names that have been streamed on Spotify more than YouTube.**
```sql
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
```

11. **Find the top 3 most-viewed tracks for each artist using window functions.**
```sql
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
```

12. **Write a query to find tracks where the liveness score is above the average.**
```sql
SELECT track, 
       artist, 
	   liveness
FROM spotify
WHERE liveness > (SELECT AVG(liveness) 
FROM spotify)
ORDER BY liveness DESC; 

```
13. **Use a `WITH` clause to calculate the difference between the highest and lowest energy values for tracks in each album.**
```sql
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
```
   
14. **Find tracks where the energy-to-liveness ratio is greater than 1.2.**
```sql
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
```

15. **Calculate the cumulative sum of likes for tracks ordered by the number of views, using window functions.**
```sql
SELECT
    track,
    artist,
    views,
    likes,
    SUM(likes) OVER (ORDER BY views ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_likes
FROM spotify
ORDER BY views DESC;

```
## Query Optimization Technique 

To improve query performance, we carried out the following optimization process:

- **Initial Query Performance Analysis Using `EXPLAIN`**
    - We began by analyzing the performance of a query using the `EXPLAIN` function.
    - The query retrieved tracks based on the `artist` column, and the performance metrics were as follows:
        - Execution time (E.T.): **7 ms**
        - Planning time (P.T.): **0.17 ms**
    - Below is the **screenshot** of the `EXPLAIN` result before optimization:
      <img width="893" height="364" alt="spotify_explain_before_index" src="https://github.com/user-attachments/assets/edeb1547-47d3-4b60-a54c-6768063b692f" />


- **Index Creation on the `artist` Column**
    - To optimize the query performance, we created an index on the `artist` column. This ensures faster retrieval of rows where the artist is queried.
    - **SQL command** for creating the index:
      ```sql
      CREATE INDEX idx_artist ON spotify_tracks(artist);
      ```

- **Performance Analysis After Index Creation**
    - After creating the index, we ran the same query again and observed significant improvements in performance:
        - Execution time (E.T.): **0.153 ms**
        - Planning time (P.T.): **0.152 ms**
    - Below is the **screenshot** of the `EXPLAIN` result after index creation:
      <img width="1083" height="545" alt="spotify_explain_after_index" src="https://github.com/user-attachments/assets/1c8d7779-9bf1-4290-9759-5b04210ba5cd" />


- **Graphical Performance Comparison**
    - A graph illustrating the comparison between the initial query execution time and the optimized query execution time after index creation.
    - **Graph view** shows the significant drop in both execution and planning times:
      ![Performance Graph](https://github.com/najirh/najirh-Spotify-Data-Analysis-using-SQL/blob/main/spotify_graphical%20view%203.png)
      ![Performance Graph](https://github.com/najirh/najirh-Spotify-Data-Analysis-using-SQL/blob/main/spotify_graphical%20view%202.png)
      ![Performance Graph](https://github.com/najirh/najirh-Spotify-Data-Analysis-using-SQL/blob/main/spotify_graphical%20view%201.png)

This optimization shows how indexing can drastically reduce query time, improving the overall performance of our database operations in the Spotify project.
---

## Technology Stack
- **Database**: PostgreSQL
- **SQL Queries**: DDL, DML, Aggregations, Joins, Subqueries, Window Functions
- **Tools**: pgAdmin 4 (or any SQL editor), PostgreSQL (via Homebrew, Docker, or direct installation)

---

## Next Steps
- **Visualize the Data**: 

- **I rather used jupyter notebook (python) to generate top 10 artists with danceable tracks**

```python
# Computeing top 10 artists by average danceability and plotting a bar chart
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
from tqdm.auto import tqdm

# Load dataset
df = pd.read_csv('cleaned_dataset.csv', encoding='utf-8')

# Show head
print(df.head())

# Compute average danceability by artist and also count
artist_stats = df.groupby('Artist', dropna=False).agg({'Danceability': ['mean','count']})
artist_stats.columns = ['Danceability_mean','Track_count']
artist_stats = artist_stats.sort_values('Danceability_mean', ascending=False)

print(artist_stats.head(10))

# Plot top 10
top10 = artist_stats.head(10).reset_index()
plt.figure(figsize=(10,6))
sns.barplot(data=top10, x='Danceability_mean', y='Artist', palette='viridis')
plt.xlabel('Average Danceability')
plt.title('Top 10 Artists by Average Danceability')
plt.xlim(0,1)
plt.tight_layout()
plt.show()

# Save top10 to csv
top10.to_csv('top10_artists_danceability.csv', index=False)
print('Saved file: top10_artists_danceability.csv')
```
---
DANCEABILITY TRACKS - TOP 10 ARTISTS
---

![Top 10 Artists](https://github.com/itmartey/najirh-Spotify-Data-Analysis-using-SQL/blob/main/Top%2010%20Artists.png)

**This visualisation identifies the artists have high tempo or danceable tracks within the dataset. By aggregating danceability scores at the artist level, we can see which performers consistently produce high-tempo, rhythmic content suitable for dance-centric platforms (like TikTok and Spotify Party playlists)**
  
---

## Contributing
If you would like to contribute to this project, feel free to fork the repository.
