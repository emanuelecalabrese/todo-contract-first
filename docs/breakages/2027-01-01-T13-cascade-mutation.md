# Cascade mutation on T13

**Date.** 2027-01-01
**Type.** Deliberate mutation test (plus one accidental mutation)
**Scope.** `db/tests/break_attempts.sql`, constraint `tasks_parent_id_fkey`

## Question

T13 is the only positive test in the suite (excluding T1): it asserts that deleting a parent
removes its whole subtree. Every other test fails by construction and has been
observed red at least once. T13 had only ever been observed green, so there was
no evidence that it is able to fail at all.

Does T13 detect a broken cascade, or would it pass regardless?

## Mutation

Both mutations were applied inside the suite transaction. The migration was never edited and the
database was never dropped.

**M1 - accidental.** A stray semicolon split the `ADD CONSTRAINT` statement, so
the foreign key was dropped and never recreated. The suite ran against a table
with no foreign key at all.

    ALTER TABLE tasks DROP CONSTRAINT tasks_parent_id_fkey;
    ALTER TABLE tasks ADD CONSTRAINT tasks_parent_id_fkey;   -- stray semicolon
        FOREIGN KEY (parent_id) REFERENCES tasks (id) ON DELETE RESTRICT;

**M2 - intended.** Same statements without the semicolon: the foreign key was
recreated with `ON DELETE RESTRICT` in place of `ON DELETE CASCADE`.

## Expected

T13 fails in `ACT`: the `DELETE` is rejected because child rows still reference
the parent.

## Observed

**M1.** T13 failed in `ASSERT`, not in `ACT`. Without a foreign key the `DELETE`
succeeded and removed only the parent, leaving the children orphaned
(`subtree_created | t`, `DELETE 1`, `subtree_deleted | f`).

T11 passed silently. Without a foreign key, inserting `parent_id = -1` succeeded,
and the log shows a successful insert directly below a label announcing
`EXPECT: rejected`:

    T11 | Non-existing parent_id | EXPECT: rejected
    INSERT 0 1

No error, no failure marker, nothing to catch the eye. The run was read as
normal.

**M2.** T13 failed in `ACT`, as expected:

    ERROR: update or delete on table "tasks" violates foreign key constraint
           "tasks_parent_id_fkey" on table "tasks"
    DETAIL: Key (id)=(183) is still referenced from table "tasks".

With both mutations removed, the suite returned fully green.

## Findings

1. **T13 is able to fail, and it fails where the defect is.** M2 produced a red
   in `ACT`; M1, a different defect, produced a red in `ASSERT`.

2. **The precondition assertion makes the red trustworthy.** `subtree_created`
   proves the three rows existed, so `subtree_deleted | f` means "rows
   remained". Without it the result would have been ambiguous.

3. **A negative test that wrongly passes produces no signal.** This is the
   finding that matters, and it was reached by accident. The psql harness
   reports an expected error and an unexpected success in the same way: as
   ordinary output. T11 was failing and nothing said so.

4. M1 came from a stray semicolon, the same class of defect that broke this
   suite once before. Not worth analysing further as a human error; worth
   preventing mechanically.

## Actions

- **Done.** Keep the precondition assertion in T13.
- **Convention.** Every positive test asserts its precondition, not only its
  outcome.
- **Immediate.** When probing with DDL, confirm the schema with `\d tasks`
  before reading the results: M1 was visible in the schema a full run before it
  was visible in the log.
  