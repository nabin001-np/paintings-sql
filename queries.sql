

1) Fetch all the paintings which are not displayed on any museums?

SELECT *
FROM work
WHERE museum_id IS NULL





2) Are there museuems without any paintings?

-- SELECT DISTINCT museum_id
-- FROM work
-- WHERE museum_id IS NOT NULL --57

-- SELECT DISTINCT museum_id
-- FROM museum -- 57 museums
-- GROUP BY museum_id

SELECT *
FROM museum m
LEFT JOIN  work w
	on m.museum_id = w.museum_id
WHERE w.museum_id IS NULL 
						-- empty Table




3) How many paintings have an asking price of more than their regular price? 


	SELECT count(*) as n
	FROM product_size
	WHERE sale_price >regular_price

	

4) Identify the paintings whose asking price is less than 50% of its regular price

	SELECT *
	FROM product_size
	WHERE sale_price < regular_price* .5


5) Which canva size costs the most?

	
	SELECT *
	FROM product_size p
	JOIN  canvas_size c
		ON c.size_id::TEXT = p.size_id
	ORDER BY p.sale_price DESC
	LIMIT 1




	
6) Delete duplicate records from work, product_size, subject and image_link tables

		SELECT *
		FROM work
		-- 14776 entries

		SELECT DISTINCT *
		FROM work
		-- 14716 entries

	DELETE  FROM work
	WHERE ctid NOT IN (
    	SELECT MIN(ctid)
    	FROM work
    	GROUP BY work_id
		);


	SELECT  *
		FROM product_size

		
	DELETE 
	FROM product_size
	WHERE ctid NOT IN (
    	SELECT MIN(ctid)
    	FROM product_size
    	GROUP BY work_id,size_id
		);


		SELECT  *
		FROM subject


	DELETE  FROM subject
	WHERE ctid NOT IN (
    	SELECT MIN(ctid)
    	FROM work
    	GROUP BY work_id
		);



		SELECT  work_id, count(*) as cnt -- 14775 vs 14715
		FROM image_link
		GROUP BY work_id, url
		HAVING COUNT(*) > 1
		ORDER BY cnt DESC
		

	DELETE  FROM image_link
	WHERE ctid NOT IN (
    	SELECT MIN(ctid)
    	FROM image_link
    	GROUP BY work_id, url
		);


		

		

7) Identify the museums with invalid city information in the given dataset

	SELECT *
	FROM museum
	WHERE city ~ '^[0-9]'


	
8) Museum_Hours table has 1 invalid entry. Identify it and remove it.

		SELECT DISTINCT day
		FROM museum_hours
		--ORDER BY open

		SELECT *
		FROM museum_hours
		WHERE day NOT IN (
    		'Monday', 'Tuesday', 'Wednesday', 
    		'Thursday', 'Friday', 'Saturday', 'Sunday'
		);


		DELETE 
		FROM museum_hours
		WHERE day NOT IN (
    		'Monday', 'Tuesday', 'Wednesday', 
    		'Thursday', 'Friday', 'Saturday', 'Sunday'
		);





9) Fetch the top 10 most famous painting subject

		SELECT  *
		FROM subject

		SELECT  subject, count(*) as cnt
		FROM subject
		GROUP BY subject
		ORDER BY cnt DESC
		LIMIT 10

	






10) Identify the museums which are open on both Sunday and Monday. Display museum name, city.


SELECT mh1.museum_id, m.name, m.city
FROM museum_hours mh1
INNER JOIN museum m
	ON m.museum_id = mh1.museum_id
WHERE mh1.day = 'Sunday' 
	AND exists (SELECT 1
		 FROM museum_hours mh2
		 WHERE mh1.museum_id = mh2.museum_id
		 AND mh2.day = 'Monday'
		)
ORDER BY m.city


SELECT * FROM museum














11) How many museums are open every single day?

	SELECT count(*)
	FROM (
		SELECT museum_id, count(*) as no_of_days_open
		FROM museum_hours
		GROUP BY museum_id
		HAVING count(*) = 7
		)



	

12) Which are the top 5 most popular museum? (Popularity is defined based on most no of paintings in a museum)

	SELECT *
	FROM museum

	
	SELECT *
	FROM work -- 14716 works


	SELECT museum_id, count(*) as no_of_paintings
	FROM work
	WHERE museum_id is NOT NULL
	GROUP BY museum_id
	ORDER BY no_of_paintings DESC
	LIMIT 5



	






13) Who are the top 5 most popular artist? (Popularity is defined based on most no of paintings done by an artist)

		SELECT a.artist_id, a.full_name, a.nationality, w.no_of_works
		FROM artist a
		RIGHT JOIN (

		SELECT artist_id, count(*) as no_of_works
		FROM work
		WHERE artist_id IS NOT NULL
		GROUP BY artist_id
		ORDER by no_of_works DESC
		LIMIT 5) w

		ON a.artist_id = w.artist_id



	
14) Display the 3 least popular canva sizes


		SELECT *
		FROM canvas_size


		
		SELECT *, ranking
		FROM (
			SELECT cs.size_id, count(*) as cnt,
				dense_rank() over (ORDER BY count(*)) as ranking
			FROM work w
			JOIN product_size ps 
				ON ps.work_id=w.work_id
			JOIN canvas_size cs 
				ON cs.size_id::text = ps.size_id
			GROUP BY cs.size_id,cs.label
			ORDER BY cnt ASC) x
		WHERE x.ranking <= 3
	








15) Which museum is open for the longest during a day. 
Dispay museum name, state and hours open and which day?

SELECT m.museum_id,m.name,  m.state, mh.day, 
	(TO_TIMESTAMP(close, 'HH:MI:PM'):: TIME - TO_TIMESTAMP(open, 'HH:MI:AM'):: TIME) 
		as duration
FROM museum_hours mh
FULL JOIN museum m
	ON mh.museum_id = m.museum_id
ORDER BY duration DESC
LIMIT 1






16) Which museum has the most no of most popular painting style?

		SELECT style, count(*), dense_rank() over (ORDER BY count(*) DESC) as rnk
		FROM work
		WHERE style IS NOT NULL
		GROUP BY style -- ranking

		SELECT *
		FROM museum 

		SELECT  m.museum_id , x.rnk as rank_of_art, count(*) as no_of_art_of_this_style
		FROM work w
		JOIN museum m
			ON m.museum_id = w.museum_id
		RIGHT JOIN (
			SELECT style, count(*) as cnt, dense_rank() over (ORDER BY count(*) DESC) as rnk
			FROM work
			WHERE style IS NOT NULL
			GROUP BY style -- ranking
			)x
			ON w.style = x.style
		GROUP BY m.museum_id, x.rnk
		HAVING x.rnk = 1
		ORDER BY no_of_art_of_this_style DESC
		LIMIT 1
		
		
		
		


17) Display the country and the city with most no of museums. 
 Output 2 seperate columns to mention the city and country. 
 If there are multiple value, seperate them with comma.

WITH city_rank AS 
	(SELECT city, count(city) as ci,
		rank() OVER (order by count(city) DESC) as rnk
	FROM museum
	GROUP BY CITY
	ORDER BY ci DESC),
country_rank AS
	(SELECT country, count(1) as ci,
		rank() OVER (order by count(1) DESC) as rnk
	FROM museum
	GROUP BY country)
SELECT 
	STRING_AGG(DISTINCT city, ',') AS top_cities,
		STRING_AGG(DISTINCT country, ',') AS top_contries

FROM city_rank, country_rank
WHERE city_rank.rnk =1 
	AND country_rank.rnk = 1



