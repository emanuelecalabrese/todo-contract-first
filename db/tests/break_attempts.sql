-- Constraint test suite for the tasks table
-- Run: psql -U postgres -d todo_dev -f db/tests/break_attempts.sql
-- Expected results are documented in db/tests/test-cases.md

\set ON_ERROR_STOP off
\set ON_ERROR_ROLLBACK on

BEGIN;

-- T01 - Minimal valid task
-- EXPECTED: OK - row created; 
--                status 'to_do', version 1, 
--                timestamps set, parent_id NULL

\warn 'T01 | minimal valid task | EXPECT: OK'

INSERT INTO tasks (title)
VALUES ('T01 - Minimal valid task')
RETURNING id,
          status,
          version,
          parent_id,
          created_at IS NOT NULL AS has_created_at;

-- T02 - NULL title
-- EXPECTED: rejected
-- CONSTRAINTS: tasks_title_not_null

\warn 'T02 | NULL title | EXPECT: rejected'

INSERT INTO tasks (title)
VALUES (NULL);

-- T03 - Empty title
-- EXPECTED: rejected
-- CONSTRAINTS: tasks_title_is_not_empty

\warn 'T03 | Empty title | EXPECT: rejected'

INSERT INTO tasks (title)
VALUES ('');

-- T04 - Whitespaces in title
-- EXPECTED: rejected
-- CONSTRAINTS: tasks_title_is_not_empty

\warn 'T04 | Whitespaces in title | EXPECT: rejected'

INSERT INTO tasks (title)
VALUES ('   ');

-- T05 - status 'pizza'
-- EXPECTED: rejected
-- CONSTRAINTS: tasks_status_is_valid

\warn 'T05 | status pizza | EXPECT: rejected'

INSERT INTO tasks (title, status)
VALUES ('T05 - status pizza', 'pizza');

-- T06 - status 'TO DO'
-- EXPECTED: rejected
-- CONSTRAINTS: tasks_status_is_valid

\warn 'T06 | status TO DO | EXPECT: rejected'

INSERT INTO tasks (title, status)
VALUES ('T06 - status TO DO', 'TO DO');

-- T07 - status 'DONE'
-- EXPECTED: rejected
-- CONSTRAINTS: tasks_status_is_valid

\warn 'T07 | status DONE | EXPECT: rejected'

INSERT INTO tasks (title, status)
VALUES ('T07 - status DONE', 'DONE');

-- T08 - status NULL
-- EXPECTED: rejected
-- CONSTRAINTS: tasks_status_not_null

\warn 'T08 | status NULL | EXPECT: rejected'

INSERT INTO tasks (title, status)
VALUES ('T08 - status NULL', NULL);

-- T09 - version = 0
-- EXPECTED: rejected
-- CONSTRAINTS: tasks_version_is_positive

\warn 'T09 | version = 0 | EXPECT: rejected'

INSERT INTO tasks (title, version)
VALUES ('T09 - version = 0', 0);

-- T10 - version = NULL
-- EXPECTED: rejected
-- CONSTRAINTS: tasks_version_is_positive

\warn 'T10 | version = NULL | EXPECT: rejected'

INSERT INTO tasks (title, version)
VALUES ('T10 - version = NULL', NULL);

-- T11 - Non-existing parent_id
-- EXPECTED: rejected
-- CONSTRAINTS: tasks_parent_id_fkey

\warn 'T11 | Non-existing parent_id | EXPECT: rejected'

INSERT INTO tasks (title, parent_id)
VALUES ('T11 - Non-existing parent_id', -1);

-- T12 - Task set as its own parent(UPDATE)
-- EXPECTED: rejected
-- CONSTRAINTS: tasks_parent_is_not_self

\warn 'T12 | Task set as its own parent(UPDATE) | EXPECT: rejected'

-- ARRANGE

INSERT INTO tasks (title)
VALUES ('T12 - self parent')
RETURNING id;

-- ACT

UPDATE tasks SET parent_id = id 
WHERE title = 'T12 - self parent';

-- T13 - Delete parent with a three-level subtree
-- EXPECTED: OK - Parent and all descendants deleted
-- CONSTRAINTS: tasks_parent_id_fkey (ON DELETE CASCADE)

\warn 'T13 | Delete parent with a three-level subtree | EXPECT: OK'

-- ARRANGE

-- PARENT TASK - FIRST LEVEL
INSERT INTO tasks (title)
VALUES ('T13 - First level')
RETURNING id AS p_id
\gset

-- CHILD TASK - SECOND LEVEL
INSERT INTO tasks (title, parent_id)
VALUES ('T13 - Second level', :p_id)
RETURNING id AS c1_id
\gset

-- CHILD TASK - THIRD LEVEL
INSERT INTO tasks (title, parent_id)
VALUES ('T13 - Third level', :c1_id)
RETURNING id AS c2_id
\gset

-- PRECONDITION
SELECT count(*) = 3 AS subtree_created
FROM tasks WHERE id IN (:p_id, :c1_id, :c2_id);

-- ACT
DELETE FROM tasks WHERE id = :p_id
RETURNING id,
          title;

-- ASSERT
SELECT count(*) = 0 AS subtree_deleted
FROM tasks
WHERE id IN (:p_id, :c1_id, :c2_id);

-- T14 - Cycle A -> B -> A
-- EXPECTED: rejected

\warn 'T14 | Cycle A -> B -> A | EXPECT: rejected | KNOWN ISSUE #1: accepted'

-- ARRANGE

-- PARENT TASK - A
INSERT INTO tasks (title)
VALUES ('T14 - A')
RETURNING id AS a_id
\gset

-- CHILD TASK - B
INSERT INTO tasks (title, parent_id)
VALUES ('T14 - B', :a_id)
RETURNING id AS b_id
\gset

-- PRECONDITION
SELECT count(*) = 2 AS chain_created
FROM tasks WHERE id IN (:a_id, :b_id);

-- ACT
UPDATE tasks SET parent_id = :b_id 
WHERE title = 'T14 - A';

-- ASSERT (known issue #1: cycles are accepted)
SELECT EXISTS (
    SELECT 1
    FROM tasks a
    JOIN tasks b ON a.parent_id = b.id
    WHERE b.parent_id = a.id
) AS cycle_exists;

-- T15 - Title with a single tab
-- EXPECTED: rejected
-- CONSTRAINTS: tasks_title_is_not_empty

\warn 'T15 | Title with a single tab | EXPECT: rejected'

INSERT INTO tasks (title)
VALUES (E'\t')
RETURNING id,
          length(title) AS title_length,
          title = E'\t' AS title_is_tab;

ROLLBACK;