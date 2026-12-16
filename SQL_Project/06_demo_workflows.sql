-- =====================================================================
-- 06_demo_workflows.sql  —  pgAdmin live demo: 3 end-to-end scenarios
-- Run 01, 02, and 04 first (clean seed state).
-- Select and execute each step separately (Query Tool -> select lines -> F5).
-- The script is re-runnable: each scenario resets itself.
-- =====================================================================


-- =====================================================================
-- WORKFLOW 1: Team journey from registration to project submission
--             (team -> participants -> registration -> approval -> project -> status report)
-- =====================================================================

-- 1.0 Reset (for re-running demo)
DELETE FROM participants WHERE email IN ('demo.leader@adnsu.edu.az', 'demo.member@adnsu.edu.az');
DELETE FROM teams WHERE team_name = 'Demo Robotics';

-- 1.1 Create a new team
INSERT INTO teams (team_name, university) VALUES ('Demo Robotics', 'ADNSU');

-- 1.2 Create two participants and add them to the team (leader + member)
INSERT INTO participants (full_name, email, age) VALUES
  ('Demo Leader', 'demo.leader@adnsu.edu.az', 21),
  ('Demo Member', 'demo.member@adnsu.edu.az', 22);

INSERT INTO team_members (participant_id, team_id, role)
SELECT p.participant_id, t.team_id,
       CASE WHEN p.email = 'demo.leader@adnsu.edu.az' THEN 'leader' ELSE 'member' END
FROM participants p, teams t
WHERE p.email IN ('demo.leader@adnsu.edu.az', 'demo.member@adnsu.edu.az')
  AND t.team_name = 'Demo Robotics';

-- 1.3 Team registers for Robotics Cup 2026 (status = pending)
INSERT INTO registrations (team_id, competition_id)
SELECT t.team_id, c.competition_id
FROM teams t, competitions c
WHERE t.team_name = 'Demo Robotics' AND c.competition_name = 'Robotics Cup';

-- 1.4 Organizer approves the registration
UPDATE registrations
SET status = 'approved'
WHERE team_id = (SELECT team_id FROM teams WHERE team_name = 'Demo Robotics')
  AND competition_id = (SELECT competition_id FROM competitions WHERE competition_name = 'Robotics Cup');

-- 1.5 Team submits its project
INSERT INTO submissions (registration_id, project_name, category)
SELECT r.registration_id, 'DemoBot', 'Robotics'
FROM registrations r JOIN teams t USING (team_id)
WHERE t.team_name = 'Demo Robotics';

-- 1.6 Result: team status (member count, submission count, registration status)
SELECT team_name, competition_name, competition_year,
       registration_status, members, submissions, evaluations, avg_score
FROM v_team_status
WHERE team_name = 'Demo Robotics';


-- =====================================================================
-- WORKFLOW 2: Jury evaluation and automatic leaderboard
--             (In AI Startup Pitch 2026, FraudShield and VoiceBot AZ are not yet evaluated)
-- =====================================================================

-- 2.0 Reset: delete evaluations for these two projects
DELETE FROM evaluations
WHERE submission_id IN (SELECT submission_id FROM submissions
                        WHERE project_name IN ('FraudShield', 'VoiceBot AZ'));

-- 2.1 BEFORE: leaderboard shows only 2 projects
SELECT rank, team_name, project_name, reviews, avg_score
FROM v_leaderboard
WHERE competition_name = 'AI Startup Pitch'
ORDER BY rank;

-- 2.2 Un-evaluated projects so far (Q10 logic)
--     (If Workflow 1 was executed, DemoBot also appears in the list — it is not evaluated yet either)
SELECT s.project_name, t.team_name
FROM submissions s
JOIN registrations r ON r.registration_id = s.registration_id
JOIN teams t ON t.team_id = r.team_id
LEFT JOIN evaluations e ON e.submission_id = s.submission_id
GROUP BY s.submission_id, s.project_name, t.team_name
HAVING COUNT(e.evaluation_id) = 0;

-- 2.3 Three jury members evaluate both projects
INSERT INTO evaluations (reviewer_id, submission_id, score, comments)
SELECT rv.reviewer_id, s.submission_id, v.score, v.comments
FROM (VALUES
  ('FraudShield', 'Dr. Nurlan Safarov',   93.50, 'Excellent'),
  ('FraudShield', 'Dr. Sevda Mammadli',   91.00, 'Excellent'),
  ('FraudShield', 'Dr. Leyla Karimova',   88.25, 'Very good'),
  ('VoiceBot AZ', 'Dr. Sevda Mammadli',   84.00, 'Very good'),
  ('VoiceBot AZ', 'Prof. Tahir Guliyev',  79.50, 'Good'),
  ('VoiceBot AZ', 'Dr. Leyla Karimova',   82.75, 'Very good')
) AS v(project_name, reviewer_name, score, comments)
JOIN submissions s ON s.project_name = v.project_name
JOIN reviewers  rv ON rv.full_name   = v.reviewer_name;

-- 2.4 AFTER: leaderboard updates automatically (view is recomputed each time)
SELECT rank, team_name, project_name, reviews, avg_score
FROM v_leaderboard
WHERE competition_name = 'AI Startup Pitch'
ORDER BY rank;

-- 2.5 Team score via function and overall competition metrics
SELECT fn_team_score(13, 4) AS fraudshield_team_score;   -- FinGuard (team 13)
SELECT * FROM v_competition_summary ORDER BY competition_year, competition_name;


-- =====================================================================
-- WORKFLOW 3: Enforcing business rules and atomic transaction
-- =====================================================================

-- 3.0 Reset
DELETE FROM teams WHERE team_name IN ('Demo Pending', 'Demo Overlap', 'Demo Atomic');
DELETE FROM participants WHERE email = 'demo.atomic@unec.edu.az';

-- 3.1 Rule: a project with a pending registration cannot be evaluated -> rejected by trigger
--     (Output appears in the Messages tab; block catches the error so the demo does not stop)
DO $$ BEGIN
  INSERT INTO teams (team_name, university) VALUES ('Demo Pending', 'ADNSU');
  INSERT INTO registrations (team_id, competition_id, status)
  SELECT team_id, 5, 'pending' FROM teams WHERE team_name = 'Demo Pending';
  INSERT INTO submissions (registration_id, project_name, category)
  SELECT r.registration_id, 'PendingDemo', 'Robotics'
  FROM registrations r JOIN teams t USING (team_id) WHERE t.team_name = 'Demo Pending';
  INSERT INTO evaluations (reviewer_id, submission_id, score)
  SELECT 1, submission_id, 80 FROM submissions WHERE project_name = 'PendingDemo';
  RAISE NOTICE '3.1 ERROR: evaluation was allowed!';
EXCEPTION WHEN raise_exception THEN
  RAISE NOTICE '3.1 REJECTED (trigger): %', SQLERRM;
END $$;

-- 3.2 Rule: the same participant cannot compete in two teams in the same competition -> rejected by trigger
DO $$ BEGIN
  INSERT INTO teams (team_name, university) VALUES ('Demo Overlap', 'ADNSU');
  INSERT INTO team_members (participant_id, team_id, role)
  SELECT 1, team_id, 'member' FROM teams WHERE team_name = 'Demo Overlap';   -- participant 1 is in Code Falcons
  INSERT INTO registrations (team_id, competition_id, status)
  SELECT team_id, 1, 'pending' FROM teams WHERE team_name = 'Demo Overlap';  -- already registered in competition 1
  RAISE NOTICE '3.2 ERROR: overlap was allowed!';
EXCEPTION WHEN raise_exception THEN
  RAISE NOTICE '3.2 REJECTED (trigger): %', SQLERRM;
END $$;

-- 3.3 Atomic transaction: team + participant + membership + registration either all succeed or none do
BEGIN;
  INSERT INTO teams (team_name, university) VALUES ('Demo Atomic', 'UNEC');
  INSERT INTO participants (full_name, email, age)
  VALUES ('Demo Atomic', 'demo.atomic@unec.edu.az', 22);
  INSERT INTO team_members (participant_id, team_id, role)
  SELECT p.participant_id, t.team_id, 'leader'
  FROM participants p, teams t
  WHERE p.email = 'demo.atomic@unec.edu.az' AND t.team_name = 'Demo Atomic';
  INSERT INTO registrations (team_id, competition_id, status)
  SELECT team_id, 5, 'pending' FROM teams WHERE team_name = 'Demo Atomic';
  -- Visible inside the transaction:
  SELECT t.team_name, r.status FROM teams t JOIN registrations r USING (team_id)
  WHERE t.team_name = 'Demo Atomic';
ROLLBACK;     -- can also be demonstrated with COMMIT during a live demo

-- 3.4 After ROLLBACK: 0 rows
SELECT team_name FROM teams WHERE team_name = 'Demo Atomic';


-- =====================================================================
-- END OF DEMO: re-run 02_seed_data.sql to restore the database to a clean seed state.
-- =====================================================================