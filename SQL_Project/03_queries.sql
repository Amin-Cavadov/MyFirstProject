-- =====================================================================
-- 03_queries.sql  —  14 meaningful analytical queries
-- Run 01 and 02 first (does not depend on 04).
-- =====================================================================

-- Q1. FILTER + ORDER BY: 2026 competitions (sorted alphabetically by name)
SELECT competition_id, competition_name, competition_year, location
FROM competitions
WHERE competition_year = 2026
ORDER BY competition_name;


-- Q2. FILTER (LIKE + BETWEEN): participants with an ADNSU email, aged 20-22
SELECT participant_id, full_name, email, age
FROM participants
WHERE email LIKE '%@adnsu.edu.az' AND age BETWEEN 20 AND 22
ORDER BY age DESC, full_name;


-- Q3. INNER JOIN (4 tables): approved registrations and submissions
SELECT c.competition_name, c.competition_year, t.team_name,
       s.project_name, s.category
FROM submissions s
JOIN registrations r ON r.registration_id = s.registration_id
JOIN teams         t ON t.team_id         = r.team_id
JOIN competitions  c ON c.competition_id  = r.competition_id
WHERE r.status = 'approved'
ORDER BY c.competition_year, c.competition_name, t.team_name;


-- Q4. LEFT JOIN: competitions with no team registrations
SELECT c.competition_id, c.competition_name, c.competition_year
FROM competitions c
LEFT JOIN registrations r ON r.competition_id = c.competition_id
WHERE r.registration_id IS NULL;



-- Q5. LEFT JOIN: participants not belonging to any team
SELECT p.participant_id, p.full_name, p.email
FROM participants p
LEFT JOIN team_members tm ON tm.participant_id = p.participant_id
WHERE tm.team_id IS NULL;


-- Q6. FULL OUTER JOIN: Innovation Challenge 2025 vs 2026 participation comparison
--     (teams participating in only one appear with NULL on the other side)
SELECT COALESCE(y25.team_name, y26.team_name) AS team_name,
       CASE WHEN y25.team_name IS NULL THEN '2026 only'
            WHEN y26.team_name IS NULL THEN '2025 only'
            ELSE 'both' END                    AS participation
FROM (SELECT t.team_id, t.team_name
      FROM registrations r JOIN teams t ON t.team_id = r.team_id
      JOIN competitions c ON c.competition_id = r.competition_id
      WHERE c.competition_name = 'Innovation Challenge' AND c.competition_year = 2025
        AND r.status = 'approved') y25
FULL OUTER JOIN
     (SELECT t.team_id, t.team_name
      FROM registrations r JOIN teams t ON t.team_id = r.team_id
      JOIN competitions c ON c.competition_id = r.competition_id
      WHERE c.competition_name = 'Innovation Challenge' AND c.competition_year = 2026
        AND r.status = 'approved') y26
  ON y25.team_id = y26.team_id
ORDER BY participation, team_name;


-- Q7. GROUP BY + COUNT: registration status distribution by competition
SELECT c.competition_name, c.competition_year, r.status, COUNT(*) AS cnt
FROM registrations r
JOIN competitions c ON c.competition_id = r.competition_id
GROUP BY c.competition_name, c.competition_year, r.status
ORDER BY c.competition_year, c.competition_name, r.status;



-- Q8. GROUP BY + HAVING: teams with 3 or more members
SELECT t.team_name, COUNT(tm.participant_id) AS members
FROM teams t
JOIN team_members tm ON tm.team_id = t.team_id
GROUP BY t.team_id, t.team_name
HAVING COUNT(tm.participant_id) > 2
ORDER BY members DESC, t.team_name;


-- Q9. AGGREGATE (AVG/MIN/MAX): average score per submission, for those with 3+ evaluations
SELECT s.project_name,
       COUNT(e.evaluation_id)  AS reviews,
       ROUND(AVG(e.score), 2)  AS avg_score,
       MIN(e.score)            AS min_score,
       MAX(e.score)            AS max_score
FROM submissions s
JOIN evaluations e ON e.submission_id = s.submission_id
GROUP BY s.submission_id, s.project_name
HAVING COUNT(e.evaluation_id) >= 3
ORDER BY avg_score DESC;




-- Q10. LEFT JOIN + GROUP BY: submissions that have not received any evaluations yet
SELECT s.project_name, t.team_name
FROM submissions s
JOIN registrations r ON r.registration_id = s.registration_id
JOIN teams t         ON t.team_id = r.team_id
LEFT JOIN evaluations e ON e.submission_id = s.submission_id
GROUP BY s.submission_id, s.project_name, t.team_name
HAVING COUNT(e.evaluation_id) = 0;



-- Q11. SUBQUERY (scalar): evaluations with a score above the overall average
SELECT e.evaluation_id, s.project_name, rv.full_name AS reviewer, e.score
FROM evaluations e
JOIN submissions s ON s.submission_id = e.submission_id
JOIN reviewers  rv ON rv.reviewer_id  = e.reviewer_id
WHERE e.score > (SELECT AVG(score) FROM evaluations)
ORDER BY e.score DESC
LIMIT 10;


-- Q12. SUBQUERY (IN): teams that submitted a project in the 'Energy' category
SELECT team_id, team_name, university
FROM teams
WHERE team_id IN (
    SELECT r.team_id
    FROM registrations r
    JOIN submissions s ON s.registration_id = r.registration_id
    WHERE s.category = 'Energy')
ORDER BY team_name;



-- Q13. SUBQUERY (NOT EXISTS): teams that have never submitted a project
SELECT t.team_name, t.university
FROM teams t
WHERE NOT EXISTS (
    SELECT 1
    FROM registrations r
    JOIN submissions s ON s.registration_id = r.registration_id
    WHERE r.team_id = t.team_id)
ORDER BY t.team_name;



-- Q14. SUBQUERY (FROM) + window function (RANK OVER PARTITION BY):
--      highest-scoring project per competition (leaderboard leader)
SELECT competition_name, competition_year, project_name, team_name, avg_score
FROM (
    SELECT c.competition_name, c.competition_year, s.project_name, t.team_name,
           ROUND(AVG(e.score), 2) AS avg_score,
           RANK() OVER (PARTITION BY c.competition_id
                        ORDER BY AVG(e.score) DESC) AS rnk
    FROM evaluations e
    JOIN submissions  s ON s.submission_id   = e.submission_id
    JOIN registrations r ON r.registration_id = s.registration_id
    JOIN teams        t ON t.team_id         = r.team_id
    JOIN competitions c ON c.competition_id  = r.competition_id
    GROUP BY c.competition_id, c.competition_name, c.competition_year,
             s.submission_id, s.project_name, t.team_name
) ranked
WHERE rnk = 1
ORDER BY competition_year, competition_name;