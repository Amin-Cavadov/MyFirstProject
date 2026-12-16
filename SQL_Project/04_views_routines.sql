-- =====================================================================
-- 04_views_routines.sql  —  3 views, 1 function, 2 triggers
-- Run 01 and 02 first.
-- =====================================================================

-- VIEW 1: v_leaderboard -- leaderboard table by competition
CREATE OR REPLACE VIEW v_leaderboard AS
SELECT c.competition_id,
       c.competition_name,
       c.competition_year,
       RANK() OVER (PARTITION BY c.competition_id
                    ORDER BY AVG(e.score) DESC)        AS rank,
       t.team_name,
       s.project_name,
       s.category,
       COUNT(e.evaluation_id)                          AS reviews,
       ROUND(AVG(e.score), 2)                          AS avg_score
FROM evaluations e
JOIN submissions   s ON s.submission_id   = e.submission_id
JOIN registrations r ON r.registration_id = s.registration_id
JOIN teams         t ON t.team_id         = r.team_id
JOIN competitions  c ON c.competition_id  = r.competition_id
GROUP BY c.competition_id, c.competition_name, c.competition_year,
         s.submission_id, s.project_name, s.category, t.team_name;



--  VIEW 2: v_team_status -- status report for each team/competition
CREATE OR REPLACE VIEW v_team_status AS
SELECT t.team_id,
       t.team_name,
       c.competition_name,
       c.competition_year,
       r.status                              AS registration_status,
       (SELECT COUNT(*) FROM team_members tm
         WHERE tm.team_id = t.team_id)       AS members,
       COUNT(DISTINCT s.submission_id)       AS submissions,
       COUNT(e.evaluation_id)                AS evaluations,
       ROUND(AVG(e.score), 2)                AS avg_score
FROM registrations r
JOIN teams        t ON t.team_id        = r.team_id
JOIN competitions c ON c.competition_id = r.competition_id
LEFT JOIN submissions s ON s.registration_id = r.registration_id
LEFT JOIN evaluations e ON e.submission_id   = s.submission_id
GROUP BY t.team_id, t.team_name, c.competition_id, c.competition_name,
         c.competition_year, r.registration_id, r.status;



-- VIEW 3: v_competition_summary -- overall competition metrics
CREATE OR REPLACE VIEW v_competition_summary AS
SELECT c.competition_id,
       c.competition_name,
       c.competition_year,
       COUNT(DISTINCT r.registration_id)                              AS registrations,
       COUNT(DISTINCT r.registration_id) FILTER (WHERE r.status = 'approved') AS approved,
       COUNT(DISTINCT s.submission_id)                                AS submissions,
       ROUND(AVG(e.score), 2)                                         AS avg_score
FROM competitions c
LEFT JOIN registrations r ON r.competition_id  = c.competition_id
LEFT JOIN submissions   s ON s.registration_id = r.registration_id
LEFT JOIN evaluations   e ON e.submission_id   = s.submission_id
GROUP BY c.competition_id, c.competition_name, c.competition_year;



-- FUNCTION: fn_team_score(team_id, competition_id)
-- Team's average score in the competition (averaged across submissions). NULL if none exist.

CREATE OR REPLACE FUNCTION fn_team_score(p_team_id INT, p_competition_id INT)
RETURNS NUMERIC
LANGUAGE sql STABLE AS $$
    SELECT ROUND(AVG(e.score), 2)
    FROM registrations r
    JOIN submissions s ON s.registration_id = r.registration_id
    JOIN evaluations e ON e.submission_id   = s.submission_id
    WHERE r.team_id = p_team_id AND r.competition_id = p_competition_id;
$$;



-- TRIGGER 1: the same participant cannot compete on behalf of two different teams
-- in the same competition (only 'pending'/'approved' registrations are counted).

CREATE OR REPLACE FUNCTION fn_check_member_overlap()
RETURNS TRIGGER
LANGUAGE plpgsql AS $$
DECLARE
    v_name TEXT;
BEGIN
    IF NEW.status IN ('pending', 'approved') THEN
        SELECT p.full_name INTO v_name
        FROM team_members mine
        JOIN team_members other
             ON other.participant_id = mine.participant_id
            AND other.team_id <> mine.team_id
        JOIN registrations r
             ON r.team_id = other.team_id
            AND r.competition_id = NEW.competition_id
            AND r.status IN ('pending', 'approved')
            AND r.registration_id IS DISTINCT FROM NEW.registration_id
        JOIN participants p ON p.participant_id = mine.participant_id
        WHERE mine.team_id = NEW.team_id
        LIMIT 1;

        IF FOUND THEN
            RAISE EXCEPTION
              'Participant "%" is already registered in this competition on behalf of another team', v_name
              USING ERRCODE = 'P0001';
        END IF;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_registrations_member_overlap ON registrations;
CREATE TRIGGER trg_registrations_member_overlap
    BEFORE INSERT OR UPDATE OF team_id, competition_id, status ON registrations
    FOR EACH ROW EXECUTE FUNCTION fn_check_member_overlap();




-- TRIGGER 2: only a submission with an 'approved' registration can be evaluated

CREATE OR REPLACE FUNCTION fn_check_evaluation_allowed()
RETURNS TRIGGER
LANGUAGE plpgsql AS $$
DECLARE
    v_status VARCHAR(30);
BEGIN
    SELECT r.status INTO v_status
    FROM submissions s
    JOIN registrations r ON r.registration_id = s.registration_id
    WHERE s.submission_id = NEW.submission_id;

    IF v_status IS DISTINCT FROM 'approved' THEN
        RAISE EXCEPTION
          'Submission (id=%) cannot be evaluated: registration status is "%"',
          NEW.submission_id, COALESCE(v_status, 'none')
          USING ERRCODE = 'P0001';
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_evaluations_only_approved ON evaluations;
CREATE TRIGGER trg_evaluations_only_approved
    BEFORE INSERT OR UPDATE OF submission_id ON evaluations
    FOR EACH ROW EXECUTE FUNCTION fn_check_evaluation_allowed();