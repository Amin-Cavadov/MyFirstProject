SQL Competition Management System

</p>📌 Project Overview

This project is a relational database system designed to manage competitions, teams, participants, registrations, submissions, and evaluations.

The main goal is to demonstrate practical SQL and PL/pgSQL skills through database design, data management, analytical queries, automation, and testing.

🗂️ Project Structure

SQL_Project/
│
├── 01_create_tables.sql
├── 02_insert_data.sql
├── 03_queries.sql
├── 04_views_routines.sql
├── 05_tests.sql
├── 06_demo_workflows.sql
│
└── diagrams/
    ├── ER_Diagram.png
    └── ER_Diagram.drawio

📚 Project Modules

01 - Database Design

File: "01_create_tables.sql"

- Creates relational database tables.
- Defines Primary Keys and Foreign Keys.
- Establishes relationships between entities.
- Applies database constraints.
- Ensures data integrity.

02 - Data Insertion

File: "02_insert_data.sql"

- Inserts sample records into database tables.
- Adds competition, team, registration, submission, and evaluation data.
- Prepares data for testing and analysis.

03 - SQL Queries

File: "03_queries.sql"

- SELECT statements
- JOIN operations
- GROUP BY and HAVING
- Aggregate functions
- Subqueries
- Window functions
- Data filtering and sorting

04 - Views and Routines

File: "04_views_routines.sql"

Views:

- "v_leaderboard" – Displays competition rankings based on average evaluation scores.
- "v_team_status" – Shows team activity and evaluation information.
- "v_competition_summary" – Provides overall competition statistics.

Function:

- "fn_check_evaluation_allowed" – Checks whether a submission is eligible for evaluation.

Triggers:

- "trg_evaluations_only_approved" – Prevents evaluations for submissions without approved registrations.
- Additional trigger logic for database integrity.

05 - Tests

File: "05_tests.sql"

- Tests database constraints.
- Checks relationships between tables.
- Verifies functions and triggers.
- Tests database operations and expected behavior.

06 - Demo Workflows

File: "06_demo_workflows.sql"

- Demonstrates practical competition management scenarios.
- Shows interactions between database tables.
- Demonstrates registration and submission workflows.
- Illustrates evaluation and competition management operations.

🧩 Entity Relationship Diagram

The ER Diagram illustrates the database architecture, including entities, attributes, primary keys, foreign keys, and relationships.

"Database ER Diagram" (SQL_Project/diagrams/ER_Diagram.png)

The editable diagram source is also included in the "diagrams" folder.

🛠️ Technologies Used

- PostgreSQL
- SQL
- PL/pgSQL
- Visual Studio Code
- Git
- GitHub
- Draw.io

🎯 Key Learning Outcomes

Through this project, I practiced:

- Relational Database Design
- Database Normalization
- Primary and Foreign Keys
- Constraints and Data Integrity
- Advanced SQL Queries
- Joins and Subqueries
- Window Functions
- Views and Stored Routines
- Functions and Triggers
- Database Testing
- Git Version Control

👨‍💻 Author

Amin Cavadov


This project is part of my continuous learning journey in SQL development and database management.

---

Built with PostgreSQL and a passion for learning databases. 