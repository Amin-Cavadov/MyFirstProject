SQL Competition Management Database

Project Overview

This project is a PostgreSQL-based database system designed to manage competitions, teams, registrations, project submissions, and evaluations.

The project demonstrates SQL database design, data management, analytical queries, views, functions, and triggers.

Project Structure

MyFirstProject/
│
├── SQL_Project/
│   ├── 01_create_tables.sql
│   ├── 02_insert_data.sql
│   ├── 03_queries.sql
│   └── 04_views_routines.sql
│
├── git_practice.txt
└── README.md

SQL Files

01 - Create Tables

File: "01_create_tables.sql"

This file contains the database structure.

- Creates the necessary tables.
- Defines primary keys and foreign keys.
- Establishes relationships between tables.
- Uses constraints to maintain data integrity.

02 - Insert Data

File: "02_insert_data.sql"

This file contains sample data for the database.

- Inserts data into the tables.
- Adds competitions, teams, registrations, submissions, and evaluations.
- Provides data for testing SQL queries.

03 - SQL Queries

File: "03_queries.sql"

This file contains SQL queries for retrieving and analyzing data.

Topics covered:

- SELECT statements
- JOIN operations
- GROUP BY and HAVING
- Aggregate functions
- Subqueries
- Filtering and sorting
- Data analysis queries

04 - Views and Routines

File: "04_views_routines.sql"

This file implements advanced database functionality.

Views

- v_leaderboard – Displays competition rankings based on average evaluation scores.
- v_team_status – Provides a status report for teams, including members, submissions, evaluations, and average scores.
- v_competition_summary – Shows overall competition statistics, including registrations, approved registrations, submissions, and average scores.

Function

- fn_check_evaluation_allowed – Checks whether a submission is eligible for evaluation based on its registration status.

Triggers

- trg_evaluations_only_approved – Prevents evaluations of submissions that do not belong to approved registrations.
- Additional trigger logic enforces evaluation rules and database integrity.

## Entity Relationship Diagram (ERD)

This diagram illustrates the database structure, tables,
primary keys, foreign keys, and relationships between entities.

![Database ER Diagram](SQL_Project/diagrams/ER_Diagram.png)

Technologies Used

- PostgreSQL
- SQL
- PL/pgSQL
- Visual Studio Code
- Git
- GitHub

Key Concepts

- Relational Database Design
- Primary Keys and Foreign Keys
- Constraints
- JOINs
- Aggregate Functions
- Subqueries
- Window Functions
- Views
- Functions
- Triggers
- Database Integrity

Project Goal

The goal of this project is to develop practical SQL skills by building a relational database, inserting data, writing analytical queries, and implementing advanced database logic.

This project is part of my SQL learning journey and portfolio. 