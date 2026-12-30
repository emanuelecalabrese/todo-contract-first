-- migrate:up
CREATE TABLE tasks (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title text NOT NULL CONSTRAINT tasks_title_is_not_empty CHECK (TRIM(title) <> ''),
    description text,
    status text NOT NULL DEFAULT 'to_do' CONSTRAINT tasks_status_is_valid CHECK (status IN ('to_do', 'in_progress', 'on_hold', 'done')),
    parent_id integer REFERENCES tasks(id) ON DELETE CASCADE,
    version integer NOT NULL DEFAULT 1 CONSTRAINT tasks_version_is_positive CHECK (version > 0),
    created_at timestamp with time zone NOT NULL DEFAULT now(),
    updated_at timestamp with time zone NOT NULL DEFAULT now(),
    CONSTRAINT tasks_parent_is_not_self CHECK (parent_id IS NULL OR parent_id <> id)
);

-- In PostgreSQL a FK does not create an index on the referencing column
CREATE INDEX tasks_parent_id_idx ON tasks(parent_id);

-- migrate:down
DROP TABLE tasks;