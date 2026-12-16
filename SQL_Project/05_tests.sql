-- =====================================================================
-- 05_tests.sql  —  Valid / invalid operations, transactions, checks
-- Run 01, 02, and 04 first.
-- The script runs cleanly in both pgAdmin Query Tool and psql (no meta-commands).
-- Writes each test result to a temporary test_results table;
-- at the END of the script, all results are shown in a single table.
-- The script is re-runnable and deletes test data at the end to return the DB to its seed state.
-- =====================================================================

SET client_min_messages = NOTICE;

-- 0. Setup: clean up test data left over from a previous run
DELETE FROM participants
 WHERE email IN ('test.student@adnsu.edu.az', 'commit.student@unec.edu.az');
DELETE FROM teams
 WHERE team_name IN ('Test Squad', 'Overlap Team', 'Pending Team',
                     'Rollback Team', 'Commit Team', 'Savepoint Team');

DROP TABLE IF EXISTS test_results;
CREATE TEMP TABLE test_results (
    seq         SERIAL,
    test_id     VARCHAR(10),
    description TEXT,
    outcome     VARCHAR(10),   -- PASS / FAIL
    detail      TEXT
);


-- ---------------------------------------------------------------------
-- A. VALID operations (all should execute successfully)
-- ---------------------------------------------------------------------

-- A1. New team
INSERT INTO teams (team_name, university) VALUES ('Test Squad', 'ADNSU');

-- A2. New participant and add to team
INSERT INTO participants (full_name, email, age)
VALUES ('Test Student', 'test.student@adnsu.edu.az', 21);

INSERT INTO team_members (participant_id, team_id, role)
SELECT p.participant_id, t.team_id, 'leader'
FROM participants p, teams t
WHERE p.email = 'test.student@adnsu.edu.az' AND t.team_name = 'Test Squad';

-- A3. Competition registration (Robotics Cup 2026)
INSERT INTO registrations (team_id, competition_id, status)
SELECT t.team_id, c.competition_id, 'approved'
FROM teams t, competitions c
WHERE t.team_name = 'Test Squad' AND c.competition_name = 'Robotics Cup';

-- A4. Submission + evaluation
INSERT INTO submissions (registration_id, project_name, category)
SELECT r.registration_id, 'RoboArm', 'Robotics'
FROM registrations r JOIN teams t USING (team_id)
WHERE t.team_name = 'Test Squad';

INSERT INTO evaluations (reviewer_id, submission_id, score, comments)
SELECT 1, s.submission_id, 88.50, 'Strong prototype'
FROM submissions s WHERE s.project_name = 'RoboArm';

-- A-result: results of all four operations should appear in the database
DO $$
BEGIN
  INSERT INTO test_results (test_id, description, outcome, detail)
  SELECT 'A1-A4',
         'Valid operations: team, participant+membership, registration, submission+evaluation',
         CASE WHEN EXISTS (SELECT 1 FROM teams WHERE team_name = 'Test Squad')
               AND EXISTS (SELECT 1 FROM team_members tm
                             JOIN participants p USING (participant_id)
                            WHERE p.email = 'test.student@adnsu.edu.az')
               AND EXISTS (SELECT 1 FROM registrations r JOIN teams t USING (team_id)
                            WHERE t.team_name = 'Test Squad' AND r.status = 'approved')
               AND EXISTS (SELECT 1 FROM v_leaderboard
                            WHERE competition_name = 'Robotics Cup'
                              AND project_name = 'RoboArm' AND avg_score = 88.50)
              THEN 'PASS' ELSE 'FAIL' END,
         'RoboArm should appear in v_leaderboard with a score of 88.50';
END $$;

SELECT * FROM v_leaderboard WHERE competition_name = 'Robotics Cup';


-- ---------------------------------------------------------------------
-- B. INVALID operations (all should be rejected)
-- ---------------------------------------------------------------------

-- B1. A team cannot register for the same competition twice
DO $$ BEGIN
  INSERT INTO registrations (team_id, competition_id, status)
  SELECT t.team_id, c.competition_id, 'approved'
  FROM teams t, competitions c
  WHERE t.team_name = 'Test Squad' AND c.competition_name = 'Robotics Cup';
  INSERT INTO test_results (test_id, description, outcome, detail)
  VALUES ('B1', 'Duplicate registration (UNIQUE team_id, competition_id)', 'FAIL', 'no error raised');
EXCEPTION
  WHEN unique_violation THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B1', 'Duplicate registration (UNIQUE team_id, competition_id)', 'PASS', 'unique_violation');
  WHEN OTHERS THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B1', 'Duplicate registration (UNIQUE team_id, competition_id)', 'FAIL', SQLSTATE || ' ' || SQLERRM);
END $$;

-- B2. Invalid status value
DO $$ BEGIN
  INSERT INTO registrations (team_id, competition_id, status) VALUES (15, 5, 'maybe');
  INSERT INTO test_results (test_id, description, outcome, detail)
  VALUES ('B2', 'Invalid registration status (CHECK)', 'FAIL', 'no error raised');
EXCEPTION
  WHEN check_violation THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B2', 'Invalid registration status (CHECK)', 'PASS', 'check_violation');
  WHEN OTHERS THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B2', 'Invalid registration status (CHECK)', 'FAIL', SQLSTATE || ' ' || SQLERRM);
END $$;

-- B3. Score is outside the 0..100 range
DO $$ BEGIN
  INSERT INTO evaluations (reviewer_id, submission_id, score) VALUES (8, 1, 150);
  INSERT INTO test_results (test_id, description, outcome, detail)
  VALUES ('B3', 'Evaluation score = 150 (CHECK 0..100)', 'FAIL', 'no error raised');
EXCEPTION
  WHEN check_violation THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B3', 'Evaluation score = 150 (CHECK 0..100)', 'PASS', 'check_violation');
  WHEN OTHERS THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B3', 'Evaluation score = 150 (CHECK 0..100)', 'FAIL', SQLSTATE || ' ' || SQLERRM);
END $$;

-- B4. Same reviewer cannot evaluate the same submission twice
DO $$ BEGIN
  INSERT INTO evaluations (reviewer_id, submission_id, score)
  SELECT reviewer_id, submission_id, 70 FROM evaluations ORDER BY evaluation_id LIMIT 1;
  INSERT INTO test_results (test_id, description, outcome, detail)
  VALUES ('B4', 'Same reviewer evaluates same submission twice (UNIQUE)', 'FAIL', 'no error raised');
EXCEPTION
  WHEN unique_violation THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B4', 'Same reviewer evaluates same submission twice (UNIQUE)', 'PASS', 'unique_violation');
  WHEN OTHERS THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B4', 'Same reviewer evaluates same submission twice (UNIQUE)', 'FAIL', SQLSTATE || ' ' || SQLERRM);
END $$;

-- B5. Non-existent team (FK)
DO $$ BEGIN
  INSERT INTO registrations (team_id, competition_id) VALUES (999, 1);
  INSERT INTO test_results (test_id, description, outcome, detail)
  VALUES ('B5', 'Non-existent team_id = 999 (FK)', 'FAIL', 'no error raised');
EXCEPTION
  WHEN foreign_key_violation THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B5', 'Non-existent team_id = 999 (FK)', 'PASS', 'foreign_key_violation');
  WHEN OTHERS THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B5', 'Non-existent team_id = 999 (FK)', 'FAIL', SQLSTATE || ' ' || SQLERRM);
END $$;

-- B6. Invalid email format
DO $$ BEGIN
  INSERT INTO participants (full_name, email, age) VALUES ('Bad Email', 'not-an-email', 20);
  INSERT INTO test_results (test_id, description, outcome, detail)
  VALUES ('B6', 'Invalid email format (CHECK)', 'FAIL', 'no error raised');
EXCEPTION
  WHEN check_violation THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B6', 'Invalid email format (CHECK)', 'PASS', 'check_violation');
  WHEN OTHERS THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B6', 'Invalid email format (CHECK)', 'FAIL', SQLSTATE || ' ' || SQLERRM);
END $$;

-- B7. Duplicate email
DO $$ BEGIN
  INSERT INTO participants (full_name, email, age)
  VALUES ('Duplicate', 'novruz.aliyev@adnsu.edu.az', 20);
  INSERT INTO test_results (test_id, description, outcome, detail)
  VALUES ('B7', 'Duplicate email (UNIQUE)', 'FAIL', 'no error raised');
EXCEPTION
  WHEN unique_violation THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B7', 'Duplicate email (UNIQUE)', 'PASS', 'unique_violation');
  WHEN OTHERS THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B7', 'Duplicate email (UNIQUE)', 'FAIL', SQLSTATE || ' ' || SQLERRM);
END $$;

-- B8. full_name cannot be empty
DO $$ BEGIN
  INSERT INTO participants (full_name, email, age) VALUES (NULL, 'x@y.az', 20);
  INSERT INTO test_results (test_id, description, outcome, detail)
  VALUES ('B8', 'full_name = NULL (NOT NULL)', 'FAIL', 'no error raised');
EXCEPTION
  WHEN not_null_violation THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B8', 'full_name = NULL (NOT NULL)', 'PASS', 'not_null_violation');
  WHEN OTHERS THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B8', 'full_name = NULL (NOT NULL)', 'FAIL', SQLSTATE || ' ' || SQLERRM);
END $$;

-- B9. TRIGGER 1: the same participant cannot compete on behalf of two different teams in the same competition
--     (Participant 1 is a member of Code Falcons; Code Falcons is registered in competition 1.)
DO $$ BEGIN
  INSERT INTO teams (team_name, university) VALUES ('Overlap Team', 'ADNSU');
  INSERT INTO team_members (participant_id, team_id, role)
  SELECT 1, team_id, 'member' FROM teams WHERE team_name = 'Overlap Team';
  INSERT INTO registrations (team_id, competition_id, status)
  SELECT team_id, 1, 'pending' FROM teams WHERE team_name = 'Overlap Team';
  INSERT INTO test_results (test_id, description, outcome, detail)
  VALUES ('B9', 'Member overlap trigger (trg_registrations_member_overlap)', 'FAIL', 'no error raised');
EXCEPTION
  WHEN raise_exception THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B9', 'Member overlap trigger (trg_registrations_member_overlap)', 'PASS', SQLERRM);
  WHEN OTHERS THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B9', 'Member overlap trigger (trg_registrations_member_overlap)', 'FAIL', SQLSTATE || ' ' || SQLERRM);
END $$;

-- B10. TRIGGER 2: a submission with a 'pending' registration cannot be evaluated
DO $$ BEGIN
  INSERT INTO teams (team_name, university) VALUES ('Pending Team', 'ADNSU');
  INSERT INTO registrations (team_id, competition_id, status)
  SELECT team_id, 5, 'pending' FROM teams WHERE team_name = 'Pending Team';
  INSERT INTO submissions (registration_id, project_name, category)
  SELECT r.registration_id, 'PendingProj', 'Robotics'
  FROM registrations r JOIN teams t USING (team_id) WHERE t.team_name = 'Pending Team';
  INSERT INTO evaluations (reviewer_id, submission_id, score)
  SELECT 1, submission_id, 80 FROM submissions WHERE project_name = 'PendingProj';
  INSERT INTO test_results (test_id, description, outcome, detail)
  VALUES ('B10', 'Only approved submissions can be evaluated (trg_evaluations_only_approved)', 'FAIL', 'no error raised');
EXCEPTION
  WHEN raise_exception THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B10', 'Only approved submissions can be evaluated (trg_evaluations_only_approved)', 'PASS', SQLERRM);
  WHEN OTHERS THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B10', 'Only approved submissions can be evaluated (trg_evaluations_only_approved)', 'FAIL', SQLSTATE || ' ' || SQLERRM);
END $$;

-- B11. Participant age is outside the 16..80 range
DO $$ BEGIN
  INSERT INTO participants (full_name, email, age) VALUES ('Too Young', 'too.young@adnsu.edu.az', 5);
  INSERT INTO test_results (test_id, description, outcome, detail)
  VALUES ('B11', 'Participant age = 5 (CHECK 16..80)', 'FAIL', 'no error raised');
EXCEPTION
  WHEN check_violation THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B11', 'Participant age = 5 (CHECK 16..80)', 'PASS', 'check_violation');
  WHEN OTHERS THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B11', 'Participant age = 5 (CHECK 16..80)', 'FAIL', SQLSTATE || ' ' || SQLERRM);
END $$;

-- B12. Invalid membership role
DO $$ BEGIN
  INSERT INTO team_members (participant_id, team_id, role) VALUES (35, 15, 'captain');
  INSERT INTO test_results (test_id, description, outcome, detail)
  VALUES ('B12', 'Invalid membership role (CHECK leader/member/mentor)', 'FAIL', 'no error raised');
EXCEPTION
  WHEN check_violation THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B12', 'Invalid membership role (CHECK leader/member/mentor)', 'PASS', 'check_violation');
  WHEN OTHERS THEN
    INSERT INTO test_results (test_id, description, outcome, detail)
    VALUES ('B12', 'Invalid membership role (CHECK leader/member/mentor)', 'FAIL', SQLSTATE || ' ' || SQLERRM);
END $$;


-- ---------------------------------------------------------------------
-- C. TRANSACTION demo
-- ---------------------------------------------------------------------

-- C1. ROLLBACK: incomplete registration is rolled back
BEGIN;
  INSERT INTO teams (team_name, university) VALUES ('Rollback Team', 'ADNSU');
  INSERT INTO registrations (team_id, competition_id, status)
  SELECT team_id, 5, 'pending' FROM teams WHERE team_name = 'Rollback Team';
  -- Team is visible inside the transaction (1 row expected):
  SELECT team_name FROM teams WHERE team_name = 'Rollback Team';
ROLLBACK;

-- After ROLLBACK, the team and its registration should not exist
DO $$ BEGIN
  INSERT INTO test_results (test_id, description, outcome, detail)
  SELECT 'C1', 'ROLLBACK: team and registration rolled back',
         CASE WHEN NOT EXISTS (SELECT 1 FROM teams WHERE team_name = 'Rollback Team')
              THEN 'PASS' ELSE 'FAIL' END,
         '0 rows after ROLLBACK';
END $$;

-- C2. COMMIT: team + member + registration in a single atomic operation
BEGIN;
  INSERT INTO teams (team_name, university) VALUES ('Commit Team', 'UNEC');
  INSERT INTO participants (full_name, email, age)
  VALUES ('Commit Student', 'commit.student@unec.edu.az', 22);
  INSERT INTO team_members (participant_id, team_id, role)
  SELECT p.participant_id, t.team_id, 'leader'
  FROM participants p, teams t
  WHERE p.email = 'commit.student@unec.edu.az' AND t.team_name = 'Commit Team';
  INSERT INTO registrations (team_id, competition_id, status)
  SELECT team_id, 5, 'pending' FROM teams WHERE team_name = 'Commit Team';
COMMIT;

DO $$ BEGIN
  INSERT INTO test_results (test_id, description, outcome, detail)
  SELECT 'C2', 'COMMIT: team + member + registration saved together',
         CASE WHEN EXISTS (SELECT 1
                             FROM teams t
                             JOIN team_members tm USING (team_id)
                             JOIN registrations r USING (team_id)
                            WHERE t.team_name = 'Commit Team' AND r.status = 'pending')
              THEN 'PASS' ELSE 'FAIL' END,
         'Commit Team -> Robotics Cup (pending)';
END $$;

-- C3. SAVEPOINT: on error, only that step is rolled back.
--     In PL/pgSQL, a BEGIN ... EXCEPTION block creates an implicit SAVEPOINT; thus the script
--     does not stop with an error in pgAdmin.
BEGIN;
  INSERT INTO teams (team_name, university) VALUES ('Savepoint Team', 'ADA University');
  DO $$ BEGIN
    BEGIN   -- inner block = SAVEPOINT
      INSERT INTO registrations (team_id, competition_id, status)
      SELECT team_id, 5, 'invalid_status' FROM teams WHERE team_name = 'Savepoint Team';  -- ERROR
    EXCEPTION WHEN check_violation THEN
      RAISE NOTICE 'C3: invalid step rolled back only to SAVEPOINT';
    END;
    INSERT INTO registrations (team_id, competition_id, status)
    SELECT team_id, 5, 'pending' FROM teams WHERE team_name = 'Savepoint Team';           -- valid
  END $$;
COMMIT;

DO $$ BEGIN
  INSERT INTO test_results (test_id, description, outcome, detail)
  SELECT 'C3', 'SAVEPOINT: failed step rolled back, valid step and team preserved',
         CASE WHEN (SELECT COUNT(*) FROM registrations r JOIN teams t USING (team_id)
                     WHERE t.team_name = 'Savepoint Team') = 1
              THEN 'PASS' ELSE 'FAIL' END,
         'Only 1 (pending) registration for Savepoint Team';
END $$;

-- ---------------------------------------------------------------------
-- D. Function / View checks
-- ---------------------------------------------------------------------

-- D1. fn_team_score(1, 2) = Code Falcons' average score in Innovation Challenge 2026
--     (SolarTrack project; result is compared against an independent calculation)
DO $$ BEGIN
  INSERT INTO test_results (test_id, description, outcome, detail)
  SELECT 'D1', 'fn_team_score(1, 2) matches independent AVG calculation',
         CASE WHEN fn_team_score(1, 2) = (SELECT ROUND(AVG(e.score), 2)
                                           FROM evaluations e
                                           JOIN submissions s ON s.submission_id = e.submission_id
                                           JOIN registrations r ON r.registration_id = s.registration_id
                                          WHERE r.team_id = 1 AND r.competition_id = 2)
              THEN 'PASS' ELSE 'FAIL' END,
         'fn_team_score(1,2) = ' || COALESCE(fn_team_score(1, 2)::text, 'NULL');
END $$;

-- D2. v_leaderboard: every evaluated competition has a rank = 1 project
DO $$ BEGIN
  INSERT INTO test_results (test_id, description, outcome, detail)
  SELECT 'D2', 'v_leaderboard: rank = 1 exists for every competition',
         CASE WHEN (SELECT COUNT(DISTINCT competition_id) FROM v_leaderboard)
                 = (SELECT COUNT(DISTINCT competition_id) FROM v_leaderboard WHERE rank = 1)
              THEN 'PASS' ELSE 'FAIL' END,
         (SELECT COUNT(DISTINCT competition_id) FROM v_leaderboard) || ' competitions in ranking';
END $$;

-- D3. v_competition_summary: all competitions (including ones with no registrations) appear
DO $$ BEGIN
  INSERT INTO test_results (test_id, description, outcome, detail)
  SELECT 'D3', 'v_competition_summary: all competitions are listed',
         CASE WHEN (SELECT COUNT(*) FROM v_competition_summary) = (SELECT COUNT(*) FROM competitions)
              THEN 'PASS' ELSE 'FAIL' END,
         (SELECT COUNT(*) FROM v_competition_summary) || ' rows';
END $$;

-- Visual inspection queries
SELECT fn_team_score(1, 2) AS code_falcons_2026;

SELECT * FROM v_leaderboard
WHERE competition_name = 'Innovation Challenge' AND competition_year = 2026
ORDER BY rank;

SELECT * FROM v_team_status WHERE competition_year = 2026 ORDER BY team_name LIMIT 10;

SELECT * FROM v_competition_summary ORDER BY competition_year, competition_name;


-- ---------------------------------------------------------------------
-- E. Cleanup: delete test data (database returns to seed state)
-- ---------------------------------------------------------------------
DELETE FROM participants
 WHERE email IN ('test.student@adnsu.edu.az', 'commit.student@unec.edu.az');
DELETE FROM teams
 WHERE team_name IN ('Test Squad', 'Overlap Team', 'Pending Team',
                     'Rollback Team', 'Commit Team', 'Savepoint Team');

-- FINAL RESULT: all tests (all rows in outcome column should be PASS)
SELECT test_id, description, outcome, detail
FROM test_results
ORDER BY seq;