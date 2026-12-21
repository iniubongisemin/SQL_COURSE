-- QUERY information_schema with SELECT
-- 1. Get information on all table names in the current database, while limiting your query to the 'public' table_schema.
-- Query the right table in information_schema
SELECT table_name 
FROM information_schema.tables
-- Specify the correct table_schema value
WHERE table_schema = 'public'

-- 2. Now have a look at the columns in university_professors by selecting all entries in information_schema.columns that correspond to that table.
-- Query the right table in information_schema to get columns
SELECT column_name, data_type
FROM information_schema.columns 
WHERE table_name = 'university_professors' AND table_schema = 'public';

-- 3. How many columns does the table university_professors have?
Possible answers

- [ ] 12
- [ ] 9
- [x] 8
- [ ] 5

-- CREATE YOUR FIRST FEW TABLEs
-- 1. Create a table for the professors entity type
CREATE TABLE professors (
 firstname text,
 lastname text
);

-- Print the contents of this table
SELECT * 
FROM professors

-- 2. -- Create a table for the universities entity type
CREATE TABLE universities (
    university_shortname text,
    university text,
    university_city text
);

-- Print the contents of this table
SELECT * 
FROM universities

-- ADD A COLUMN WITH ALTER TABLE
-- Add the university_shortname column
ALTER TABLE professors
ADD COLUMN university_shortname text;

-- Print the contents of this table
SELECT * 
FROM professors

-- RENAME AND DROP COLUMNs IN affiliations
-- 1. Rename the organisation column
ALTER TABLE affiliations
RENAME COLUMN organisation TO organization;

-- 2. Delete the university_shortname column
ALTER TABLE affiliations
DROP COLUMN university_shortname;

-- MIGRATE DATA WITH INSERT INTO SELECT DISTINCT
-- 1. Insert unique professors into the new table
INSERT INTO professors 
-- Insert unique professors into the new table
SELECT DISTINCT firstname, lastname, university_shortname 
FROM university_professors;

-- Doublecheck the contents of professors
SELECT * 
FROM professors;

-- 2. 
-- Insert unique affiliations into the new table
INSERT INTO affiliations 
SELECT DISTINCT firstname, lastname, function, organization 
FROM university_professors;

-- Doublecheck the contents of affiliations
SELECT * 
FROM affiliations;

-- CONFORMING WITH DATA TYPES
-- Let's add a record to the table
INSERT INTO transactions (transaction_date, amount, fee) 
VALUES (CAST('2018-09-24' AS DATE), 5454, '30');

-- Doublecheck the contents
SELECT *
FROM transactions;

-- TYPE CASTS
-- Calculate the net amount as amount + fee
SELECT transaction_date, CAST(amount AS INTEGER) + CAST(fee AS INTEGER) AS net_amount 
FROM transactions;

-- CHANGE TYPES WITH ALTER COLUMN
-- 1. Have a look at the distinct university_shortname values in the professors table and take note of the length of the strings.
-- Select the university_shortname column
SELECT DISTINCT(university_shortname) 
FROM professors;

-- 2. Specify the correct fixed-length character type
-- Specify the correct fixed-length character type
ALTER TABLE professors
ALTER COLUMN university_shortname
TYPE CHAR(3);

-- 3. Change the type of the firstname column to varchar(64).
-- Change the type of firstname
ALTER TABLE professors
ALTER COLUMN firstname
TYPE VARCHAR(64);

-- DISALLOW NULL VALUES WITH SET NOT NULL
-- 1. Add a not-null constraint for the firstname column.
-- Disallow NULL values in firstname
ALTER TABLE professors 
ALTER COLUMN firstname SET NOT NULL;

-- 2. Add a not-null constraint for the lastname column.
-- Disallow NULL values in lastname
ALTER TABLE professors
ALTER COLUMN lastname
SET NOT NULL;

-- WHAT HAPPENS IF YOU TRY TO ENTER NULLs?
INSERT INTO professors (firstname, lastname, university_shortname)
VALUES (NULL, 'Miller', 'ETH');


-- MAKE YOUR COLUMNS UNIQUE WITH ADD CONSTRAINT 
-- 1. Make universities.university_shortname unique
ALTER TABLE universities
ADD CONSTRAINT university_shortname_unq UNIQUE(university_shortname);

-- 2. Make organizations.organization unique
ALTER TABLE organizations
ADD CONSTRAINT organization_unq UNIQUE(organization);


-- GET TO KNOW SELECT COUNT DISTINCT
-- 1. Count the number of rows in universities
SELECT COUNT(*) 
FROM universities;

-- 2. Count the number of distinct values in the university_city column
SELECT COUNT(DISTINCT("university_city")) 
FROM universities;


-- IDENTIFY KEYS WITH SELECT COUNT DISTINCT
-- Try out different combinations
SELECT COUNT(DISTINCT(firstname, lastname))
FROM professors;


-- ADD KEY CONSTRAINTS TO THE TABLES
-- 1. Rename the organization column to id
ALTER TABLE organizations
RENAME COLUMN organization TO id;

-- Make id a primary key
ALTER TABLE organizations
ADD CONSTRAINT organization_pk PRIMARY KEY (id);


-- 2. Rename the university_shortname column to id
ALTER TABLE universities
RENAME COLUMN university_shortname TO id;

-- Make id a primary key
ALTER TABLE universities
ADD CONSTRAINT university_pk PRIMARY KEY (id);


-- ADD A SERIAL SURROGATE
-- 1.  Add the new column to the table
ALTER TABLE professors 
ADD COLUMN id serial;

-- 2. Make id a primary key
ALTER TABLE professors 
ADD CONSTRAINT professors_pkey PRIMARY KEY (id);

-- 3. Have a look at the first 10 rows of professors
SELECT *
FROM professors
LIMIT 10;


-- CONCATENATE COLUMNS TO A SURROGATE KEY
-- 1. Count the number of distinct rows with columns make, model
SELECT COUNT(DISTINCT(make, model)) 
FROM cars;

-- 2. Add the id column
ALTER TABLE cars
ADD COLUMN id VARCHAR(128);

-- 3. Update id with make + model
UPDATE cars
SET id = CONCAT(make, model);

-- 4. Make id a primary key
ALTER TABLE cars
ADD CONSTRAINT id_pk PRIMARY KEY(id);

-- Have a look at the table
SELECT * FROM cars;


-- TEST YOUR KNOWLEDGE BEFORE ADVANCING
-- Create the table
CREATE TABLE students (
  last_name VARCHAR(128) NOT NULL,
  ssn INTEGER PRIMARY KEY,
  phone_no CHAR(12)
);


-- REFERENCE A TABLE WITH A FOREIGN KEY
-- 1. Rename the university_shortname column
ALTER TABLE professors
RENAME COLUMN university_shortname TO university_id;

-- 2. Add a foreign key on professors referencing universities
ALTER TABLE professors 
ADD CONSTRAINT professors_fkey FOREIGN KEY (university_id) REFERENCES universities (id);


-- EXPLORE FOREIGN KEY CONSTRAINTS
-- Try to insert a new professor
INSERT INTO professors (firstname, lastname, university_id)
VALUES ('Albert', 'Einstein', 'UZH');


-- JOIN TABLES LINKED BY A FOREIGN KEY
-- Select all professors working for universities in the city of Zurich
SELECT professors.lastname, universities.id, universities.university_city
FROM professors
JOIN universities
ON professors.university_id = universities.id
WHERE universities.university_city = 'Zurich';


-- ADD FOREIGN KEYS TO THE "AFFILIATIONS" TABLE
-- 1. Add a professor_id column
ALTER TABLE affiliations
ADD COLUMN professor_id INTEGER REFERENCES professors (id);

-- 2. Rename the organization column to organization_id
ALTER TABLE affiliations
RENAME COLUMN organization TO organization_id;

-- 3. Add a foreign key on organization_id
ALTER TABLE affiliations
ADD CONSTRAINT affiliations_organization_fkey FOREIGN KEY (organization_id) REFERENCES organizations (id);


-- POPULATE THE PROFESSOR ID COLUMN
-- 1. Have a look at the 10 first rows of affiliations
SELECT *
FROM affiliations
LIMIT 10;

-- 2. Set professor_id to professors.id where firstname, lastname correspond to rows in professors
UPDATE affiliations
SET professor_id = professors.id
FROM professors
WHERE affiliations.firstname = professors.firstname AND affiliations.lastname = professors.lastname;

-- 3. Have a look at the 10 first rows of affiliations again
SELECT *
FROM affiliations
LIMIT 10;


-- DROP "firstname" AND "lastname"
-- 1. Drop the firstname column
ALTER TABLE affiliations
DROP COLUMN firstname;

-- 2. Drop the lastname column
ALTER TABLE affiliations
DROP COLUMN lastname;

-- REFERENTIAL INTEGRITY VIOLATIONS
DELETE FROM universities WHERE id = 'EPF';
-- Possible answers
- [ ] It throws an error because the university with ID "EPF" does not exist.
- [ ] The university with ID "EPF" is deleted.
- [ ] It fails because referential integrity from universities to professors is violated.
- [x] It fails because referential integrity from professors to universities is violated.


-- CHANGE THE REFERENTIAL INTEGRITY BEHABIOUR OF A KEY
-- 1. Identify the correct constraint name
SELECT constraint_name, table_name, constraint_type
FROM information_schema.table_constraints
WHERE constraint_type = 'FOREIGN KEY';

-- 2. Drop the right foreign key constraint
ALTER TABLE affiliations
DROP CONSTRAINT affiliations_organization_id_fkey;

-- 3. Add a new foreign key constraint from affiliations to organizations which cascades deletion
ALTER TABLE affiliations
ADD CONSTRAINT affiliations_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE CASCADE;

-- 4. Delete an organization 
DELETE FROM organizations 
WHERE id = 'CUREM';

-- Check that no more affiliations with this organization exist
SELECT * FROM affiliations
WHERE organization_id = 'CUREM';


-- COUNT AFFILIATIONS PER UNIVERSITY
-- Count the total number of affiliations per university
SELECT COUNT(*), professors.university_id 
FROM affiliations
JOIN professors
ON affiliations.professor_id = professors.id
-- Group by the university ids of professors
GROUP BY professors.university_id 
ORDER BY count DESC;


-- JOIN ALL THE TABLES TOGETHER
-- 1. Join all tables
SELECT *
FROM affiliations
JOIN professors
ON affiliations.professor_id = professors.id
JOIN organizations
ON affiliations.organization_id = organizations.id
JOIN universities
ON professors.university_id = universities.id;

-- 2. Group the table by organization sector, professor ID and university city
SELECT COUNT(*), organizations.organization_sector, 
professors.id, universities.university_city
FROM affiliations
JOIN professors
ON affiliations.professor_id = professors.id
JOIN organizations
ON affiliations.organization_id = organizations.id
JOIN universities
ON professors.university_id = universities.id
GROUP BY organizations.organization_sector, 
professors.id, universities.university_city;

-- 3. Filter the table and sort it
SELECT COUNT(*), organizations.organization_sector, 
professors.id, universities.university_city
FROM affiliations
JOIN professors
ON affiliations.professor_id = professors.id
JOIN organizations
ON affiliations.organization_id = organizations.id
JOIN universities
ON professors.university_id = universities.id
WHERE organizations.organization_sector = 'Media & communication'
GROUP BY organizations.organization_sector, 
professors.id, universities.university_city
ORDER BY COUNT DESC;