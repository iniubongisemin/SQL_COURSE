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
