-- =====================================================================
-- 01_schema.sql  —  Innovation & Competition Management System (PostgreSQL)
-- Tables, constraints (PK/FK/UNIQUE/CHECK), and indexes.
-- Re-runnable: drops existing tables first.
-- Execution order: 01 -> 02 -> 03 -> 04 -> 05 (-> 06 demo)
-- =====================================================================

DROP TABLE IF EXISTS evaluations   CASCADE;
DROP TABLE IF EXISTS submissions   CASCADE;
DROP TABLE IF EXISTS registrations CASCADE;
DROP TABLE IF EXISTS team_members  CASCADE;
DROP TABLE IF EXISTS reviewers     CASCADE;
DROP TABLE IF EXISTS participants  CASCADE;
DROP TABLE IF EXISTS competitions  CASCADE;
DROP TABLE IF EXISTS teams         CASCADE;



-- teams
CREATE TABLE teams (
    team_id        INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    team_name      VARCHAR(100) NOT NULL UNIQUE,
    university     VARCHAR(100) NOT NULL,
    creation_date  DATE         NOT NULL DEFAULT CURRENT_DATE
);



-- participants
CREATE TABLE participants (
    participant_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    age            INTEGER,
    CONSTRAINT ck_participants_age   CHECK (age BETWEEN 16 AND 80),
    CONSTRAINT ck_participants_email CHECK (email LIKE '%_@_%.__%')
);


-- team_members  (teams <-> participants, M:N)
CREATE TABLE team_members (
    participant_id INTEGER     NOT NULL REFERENCES participants(participant_id) ON DELETE CASCADE,
    team_id        INTEGER     NOT NULL REFERENCES teams(team_id)               ON DELETE CASCADE,
    role           VARCHAR(50) NOT NULL DEFAULT 'member',
    PRIMARY KEY (participant_id, team_id),
    CONSTRAINT ck_team_members_role CHECK (role IN ('leader', 'member', 'mentor'))
);


-- competitions
CREATE TABLE competitions (
    competition_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    competition_name VARCHAR(100) NOT NULL,
    competition_year INTEGER      NOT NULL,
    location         VARCHAR(50),
    CONSTRAINT ck_competitions_year   CHECK (competition_year BETWEEN 2000 AND 2100),
    CONSTRAINT uq_competitions_name_year UNIQUE (competition_name, competition_year)
);

-- registrations  (teams <-> competitions, M:N)
CREATE TABLE registrations (
    registration_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    team_id           INTEGER     NOT NULL REFERENCES teams(team_id)               ON DELETE CASCADE,
    competition_id    INTEGER     NOT NULL REFERENCES competitions(competition_id) ON DELETE CASCADE,
    registration_date DATE        NOT NULL DEFAULT CURRENT_DATE,
    status            VARCHAR(30) NOT NULL DEFAULT 'pending',
    CONSTRAINT uq_registrations_team_comp UNIQUE (team_id, competition_id),
    CONSTRAINT ck_registrations_status
        CHECK (status IN ('pending', 'approved', 'rejected', 'withdrawn'))
);


-- submissions
CREATE TABLE submissions (
    submission_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    registration_id INTEGER      NOT NULL REFERENCES registrations(registration_id) ON DELETE CASCADE,
    project_name    VARCHAR(100) NOT NULL,
    category        VARCHAR(50)  NOT NULL,
    submission_date DATE         NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT uq_submissions_reg_project UNIQUE (registration_id, project_name)
);


-- reviewers
CREATE TABLE reviewers (
    reviewer_id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    specialization VARCHAR(100)
);


-- evaluations  (reviewers <-> submissions, M:N)
CREATE TABLE evaluations (
    evaluation_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reviewer_id   INTEGER      NOT NULL REFERENCES reviewers(reviewer_id)     ON DELETE RESTRICT,
    submission_id INTEGER      NOT NULL REFERENCES submissions(submission_id) ON DELETE CASCADE,
    score         DECIMAL(5,2) NOT NULL,
    review_date   DATE         NOT NULL DEFAULT CURRENT_DATE,
    comments      VARCHAR(200),
    CONSTRAINT ck_evaluations_score CHECK (score BETWEEN 0 AND 100),
    CONSTRAINT uq_evaluations_reviewer_submission UNIQUE (reviewer_id, submission_id)
);



-- Indexes
-- (1) Multi-column: "registrations by competition, filtered by status" queries
--     (leaderboard, status report) always start with competition_id
--     and filter by status. The leading column is chosen as competition_id.

CREATE INDEX idx_registrations_comp_status
    ON registrations (competition_id, status);


-- (2) PostgreSQL does NOT automatically create indexes on FK columns. Added to
-- speed up JOINs and CASCADE deletes.
-- (evaluations(reviewer_id, ...) is already covered by UNIQUE.)   
CREATE INDEX idx_submissions_registration ON submissions (registration_id);
CREATE INDEX idx_evaluations_submission   ON evaluations (submission_id);
CREATE INDEX idx_team_members_team        ON team_members (team_id);