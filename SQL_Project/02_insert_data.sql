-- =====================================================================
-- 02_seed_data.sql  —  Re-runnable sample data
-- Run 01_schema.sql first.
-- Result: 15 teams, 36 participants, 34 memberships, 5 competitions, 27 registrations,
--         19 submissions, 8 reviewers, 51 evaluations.
-- =====================================================================

TRUNCATE evaluations, submissions, registrations, team_members,
         reviewers, participants, competitions, teams RESTART IDENTITY CASCADE;



-- teams (15)
INSERT INTO teams (team_name, university, creation_date) VALUES
 ('Code Falcons',    'ADNSU',          '2025-09-10'),
 ('Neural Nomads',   'ADNSU',          '2025-09-12'),
 ('Oil & Bytes',     'ADNSU',          '2025-10-01'),
 ('Green Pulse',     'Baku State Univ','2025-10-05'),
 ('Quantum Leap',    'Baku State Univ','2025-10-15'),
 ('Solar Minds',     'ADA University', '2025-11-02'),
 ('Data Wolves',     'ADA University', '2025-11-08'),
 ('Pipeline Pioneers','ADNSU',         '2025-11-20'),
 ('Eco Innovators',  'Khazar Univ',    '2026-01-14'),
 ('EduTech Squad',   'Khazar Univ',    '2026-01-20'),
 ('Vision Lab',      'ADNSU',          '2026-02-03'),
 ('AgriBots',        'Azerbaijan Tech','2026-02-10'),
 ('FinGuard',        'UNEC',           '2026-02-18'),
 ('Voice Makers',    'UNEC',           '2026-03-01'),
 ('Cloud Nine',      'Azerbaijan Tech','2026-03-09');



 -- participants (36)
 INSERT INTO participants (full_name, email, age) VALUES
 ('Novruz Aliyev',      'novruz.aliyev@adnsu.edu.az',    20),
 ('Leyla Mammadova',    'leyla.mammadova@adnsu.edu.az',  21),
 ('Elvin Huseynov',     'elvin.huseynov@adnsu.edu.az',   22),
 ('Aysel Qasimova',     'aysel.qasimova@adnsu.edu.az',   20),
 ('Rashad Ismayilov',   'rashad.ismayilov@adnsu.edu.az', 23),
 ('Nigar Hasanova',     'nigar.hasanova@adnsu.edu.az',   21),
 ('Tural Abdullayev',   'tural.abdullayev@bsu.edu.az',   22),
 ('Gunel Aliyeva',      'gunel.aliyeva@bsu.edu.az',      20),
 ('Orkhan Baghirov',    'orkhan.baghirov@bsu.edu.az',    24),
 ('Sevinj Rzayeva',     'sevinj.rzayeva@bsu.edu.az',     21),
 ('Kamran Guliyev',     'kamran.guliyev@ada.edu.az',     22),
 ('Narmin Jafarova',    'narmin.jafarova@ada.edu.az',    20),
 ('Farid Mustafayev',   'farid.mustafayev@ada.edu.az',   23),
 ('Aynur Sadigova',     'aynur.sadigova@ada.edu.az',     21),
 ('Vusal Karimov',      'vusal.karimov@adnsu.edu.az',    22),
 ('Lala Najafova',      'lala.najafova@adnsu.edu.az',    20),
 ('Elnur Safarov',      'elnur.safarov@khazar.edu.az',   21),
 ('Samira Valiyeva',    'samira.valiyeva@khazar.edu.az', 22),
 ('Ilkin Shirinov',     'ilkin.shirinov@khazar.edu.az',  23),
 ('Zaur Ahmadov',       'zaur.ahmadov@khazar.edu.az',    20),
 ('Ulviyya Heydarova',  'ulviyya.heydarova@adnsu.edu.az',21),
 ('Murad Taghiyev',     'murad.taghiyev@adnsu.edu.az',   22),
 ('Fidan Asgarova',     'fidan.asgarova@aztu.edu.az',    20),
 ('Rufat Namazov',      'rufat.namazov@aztu.edu.az',     24),
 ('Kenul Ibrahimova',   'kenul.ibrahimova@unec.edu.az',  21),
 ('Anar Mehdiyev',      'anar.mehdiyev@unec.edu.az',     22),
 ('Sabina Orujova',     'sabina.orujova@unec.edu.az',    20),
 ('Emil Rustamov',      'emil.rustamov@unec.edu.az',     23),
 ('Turkan Bayramova',   'turkan.bayramova@aztu.edu.az',  21),
 ('Cavid Qurbanov',     'cavid.qurbanov@aztu.edu.az',    22),
 ('Mehriban Nuriyeva',  'mehriban.nuriyeva@adnsu.edu.az',20),
 ('Ramil Kazimov',      'ramil.kazimov@adnsu.edu.az',    21),
 ('Gulnar Aslanova',    'gulnar.aslanova@adnsu.edu.az',  22),
 ('Nijat Rahimov',      'nijat.rahimov@adnsu.edu.az',    20),
 ('Parvin Zeynalov',    'parvin.zeynalov@bsu.edu.az',    23),   -- no team
 ('Yusif Alakbarov',    'yusif.alakbarov@unec.edu.az',   21);   -- no team


 -- team_members: 2 members per team (participant 1..30), +4 additional members
 INSERT INTO team_members (participant_id, team_id, role)
SELECT p, (p + 1) / 2,
       CASE WHEN p % 2 = 1 THEN 'leader' ELSE 'member' END
FROM generate_series(1, 30) AS p;

INSERT INTO team_members (participant_id, team_id, role) VALUES
 (31, 1, 'member'),
 (32, 2, 'member'),
 (33, 3, 'mentor'),
 (34, 4, 'member');



 -- competitions (5)
 INSERT INTO competitions (competition_name, competition_year, location) VALUES
 ('Innovation Challenge',   2025, 'Baku'),
 ('Innovation Challenge',   2026, 'Baku'),
 ('Green Energy Hackathon', 2026, 'Ganja'),
 ('AI Startup Pitch',       2026, 'Baku'),
 ('Robotics Cup',           2026, 'Sumqayit');   -- no registrations



 -- registrations (27)
 INSERT INTO registrations (team_id, competition_id, registration_date, status) VALUES
 -- Innovation Challenge 2025
 (1, 1, '2025-10-01', 'approved'),
 (2, 1, '2025-10-02', 'approved'),
 (3, 1, '2025-10-02', 'approved'),
 (4, 1, '2025-10-03', 'approved'),
 (5, 1, '2025-10-04', 'approved'),
 (6, 1, '2025-10-05', 'approved'),
 (7, 1, '2025-10-06', 'pending'),
 (8, 1, '2025-10-07', 'withdrawn'),
-- Innovation Challenge 2026
(1, 2, '2026-03-01', 'approved'),
(2, 2, '2026-03-01', 'approved'),
(3, 2, '2026-03-02', 'approved'),
(4, 2, '2026-03-02', 'approved'),
(9, 2, '2026-03-03', 'approved'),
(10,2, '2026-03-03', 'approved'),
(11,2, '2026-03-04', 'pending'),
(12,2, '2026-03-04', 'rejected'),
-- Green Energy Hackathon 2026
(5, 3, '2026-04-01', 'approved'),
(6, 3, '2026-04-01', 'approved'),
(7, 3, '2026-04-02', 'approved'),
(8, 3, '2026-04-02', 'pending'),
(9, 3, '2026-04-03', 'approved'),
(10,3, '2026-04-03', 'approved'),
-- AI Startup Pitch 2026
(11,4, '2026-05-01', 'approved'),
(12,4, '2026-05-01', 'approved'),
(13,4, '2026-05-02', 'approved'),
(14,4, '2026-05-02', 'approved'),
(15,4, '2026-05-03', 'pending');


-- submissions (19) -- (team, competition)

INSERT INTO submissions (registration_id, project_name, category, submission_date)
SELECT r.registration_id, v.project_name, v.category, v.submission_date::date
FROM (VALUES
  (1, 1, 'SmartGrid Optimizer', 'Energy',       '2025-11-10'),
  (2, 1, 'AzeriLingo AI',       'AI',           '2025-11-11'),
  (3, 1, 'OilSpill Detector',   'Environment',  '2025-11-11'),
  (4, 1, 'CampusPay',           'FinTech',      '2025-11-12'),
  (5, 1, 'AgriSense',           'AgriTech',     '2025-11-12'),
  (1, 2, 'SolarTrack',          'Energy',       '2026-04-10'),
  (2, 2, 'StudyBuddy',          'EdTech',       '2026-04-10'),
  (3, 2, 'PipeGuard',           'Industry 4.0', '2026-04-11'),
  (4, 2, 'MedQueue',            'HealthTech',   '2026-04-11'),
  (9, 2, 'WaterWise',           'Environment',  '2026-04-12'),
  (10,2, 'EduVR',               'EdTech',       '2026-04-12'),
  (5, 3, 'WindForecast',        'Energy',       '2026-05-10'),
  (6, 3, 'HeatLoop',            'Energy',       '2026-05-10'),
  (7, 3, 'BatteryHealth',       'Energy',       '2026-05-11'),
  (9, 3, 'GreenRoute',          'Transport',    '2026-05-12'),
  (11,4, 'VisionQC',            'AI',           '2026-06-10'),
  (12,4, 'CropVision',          'AI',           '2026-06-10'),
  (13,4, 'FraudShield',         'FinTech',      '2026-06-11'),
  (14,4, 'VoiceBot AZ',         'AI',           '2026-06-11')
) AS v(team_id, competition_id, project_name, category, submission_date)
JOIN registrations r
  ON r.team_id = v.team_id AND r.competition_id = v.competition_id
ORDER BY v.competition_id, v.team_id;   -- submission_ids are always assigned in the same order (evaluations seed relies on this)



-- reviewers (8)
INSERT INTO reviewers (full_name, specialization) VALUES
 ('Prof. Rauf Aliyev',     'Energy Systems'),
 ('Dr. Sevda Mammadli',    'Artificial Intelligence'),
 ('Dr. Elchin Hasanov',    'Petroleum Engineering'),
 ('Dr. Leyla Karimova',    'Entrepreneurship'),
 ('Prof. Tahir Guliyev',   'Software Engineering'),
 ('Dr. Aygun Ismayilova',  'Environmental Science'),
 ('Dr. Nurlan Safarov',    'FinTech'),
 ('Dr. Zarifa Babayeva',   'Industrial Automation');




-- evaluations: 3 reviewers evaluate each submission (submissions 1..17);
-- submissions 18 and 19 are not evaluated yet (for outer join demo).
-- Score is based on md5 -> same result on every run (60.00 - 99.99).

INSERT INTO evaluations (reviewer_id, submission_id, score, review_date, comments)
SELECT r.reviewer_id,
       s.submission_id,
       sc.score,
       s.submission_date + 14,
       CASE WHEN sc.score >= 90 THEN 'Excellent'
            WHEN sc.score >= 80 THEN 'Very good'
            WHEN sc.score >= 70 THEN 'Good'
            ELSE 'Needs improvement' END
FROM submissions s
JOIN reviewers  r ON (s.submission_id + r.reviewer_id) % 8 IN (0, 1, 2)
CROSS JOIN LATERAL (
    SELECT ROUND(60 + (('x' || substr(md5(s.submission_id::text || '-' || r.reviewer_id::text), 1, 6))::bit(24)::int
                       % 4000) / 100.0, 2) AS score
) sc
WHERE s.submission_id <= 17;