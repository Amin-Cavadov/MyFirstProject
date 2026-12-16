SQL Project – University Project Management System

About the Project

This project focuses on managing university projects, student teams, registrations, submissions and evaluations using PostgreSQL.

The goal is to practice SQL concepts and solve practical database problems.

Database Structure

The project includes tables such as:

- Teams
- Registrations
- Submissions
- Evaluations
- Reviewers

SQL Query Explanations

Q1. Basic Data Retrieval

Retrieves information from database tables using SELECT statements.

Q2. Filtering Data

Uses WHERE conditions to filter records based on specific requirements.

Q3. JOIN Operations

Combines information from multiple tables using INNER JOIN and LEFT JOIN.

Q4. Aggregation

Uses COUNT(), SUM(), AVG(), MIN() and MAX() to calculate summary statistics.

Q5. GROUP BY and HAVING

Groups records and filters groups based on aggregate conditions.

Q6. Subqueries

Scalar Subquery

Finds evaluations with a score above the overall average score.

- Uses AVG() inside a subquery.
- Compares individual scores with the overall average.

IN Subquery

Finds teams that submitted a project in the Energy category.

- Uses IN to check whether team IDs exist in the subquery result.
- Connects teams, registrations and submissions.

NOT EXISTS Subquery

Finds teams that have never submitted a project.

- Uses NOT EXISTS.
- Checks whether a matching submission exists for each team.

Technologies Used

- PostgreSQL
- SQL
- pgAdmin 4
- Git
- GitHub

Skills Practiced

- Database Design
- CREATE TABLE and INSERT
- Primary and Foreign Keys
- JOIN Operations
- Aggregate Functions
- GROUP BY and HAVING
- Subqueries
- EXISTS and NOT EXISTS

Author

Amin Cavadov 