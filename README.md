# TODO-SQL-LAB DOCUMENTATION

## SQL USEFUL AND USED COMMANDS

### 1. Create a database

`psql -U postgres -c "CREATE DATABASE todo_dev;"`

This command will create a database named `todo_dev`. Feel free to use a different name Note that `postgres` is your user name in psql. If it is different, change it or you will receive an error.

### 2. Create the table

`psql -U postgres -d todo_dev -v ON_ERROR_STOP=1 -f db/migrations/20261219160200_create_tasks.sql`

This command is executed with some parameter that you must adapt to your setup. Those are:

- `todo_dev`: this is the database name. If your database names differently, change it with the name of your choice.
- `ON_ERROR_STOP=1`: stops psql when the first error occurs. Without it, it keeps on going and creates the table ignoring the errors.
- `db/migrations/20261219160200_create_tasks.sql`: this is the path in which I've saved my table creation script. Change it if your path or file name is different.

### 3. Breaking tests

`psql -U postgres -d todo_dev -f db/tests/break_attempts.sql`

This command runs the constraint test suite against the `tasks` table. The script configures itself with two `\set` commands: `ON_ERROR_STOP off`, so that an expected failure does not abort the run, and `ON_ERROR_ROLLBACK on`, which places an implicit `SAVEPOINT` before each statement so the transaction survives a failed one. The whole suite runs inside a transaction that ends with `ROLLBACK`, so it leaves no rows behind. The only thing that will survive the `ROLLBACK` is the sequence of the Ids.

### 4. Database deletion

`psql -U postgres -c "DROP DATABASE IF EXISTS todo_dev;"`

For this scenario, this command serves as a rewind button since it deletes the database. In a real world scenario, unless **REALLY** necessary, you will probably never use this command.
