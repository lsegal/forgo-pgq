# forgo-pgq

Compile-time checked PostgreSQL queries for [ForGo](https://github.com/lsegal/forgo).

`pgq` is a ForGo macro package. When a package that calls `pgq.Query` or
`pgq.Exec` is compiled, the SQL statement is checked against your database
migrations: every table and column must exist, and every `${value}` parameter
must be assignable to the Go type of the column it is compared with or stored
in. A mistake is a compile error at its place in the string, in `forgo build`,
`forgo vet`, and forgopls. There is no generated code and no step to run
first: changing a migration recompiles the packages that query it.

Queries run through [pgx](https://github.com/jackc/pgx). Results come back as
a slice of structs with a field for each column of the result.

## Usage

```sh
forgo get github.com/lsegal/forgo-pgq
```

```go
import "github.com/lsegal/forgo-pgq"

users := pgq.Query(ctx, db, `
	SELECT id, email FROM users WHERE id = ${userID}
`)?

user := pgq.One(pgq.Query(ctx, db, `
	SELECT id, email FROM users WHERE email = ${email}
`))?

err := pgq.Exec(ctx, db, `
	UPDATE users SET email = ${email} WHERE id = ${userID}
`)
```

`db` is anything with a pgx-style `Query` method — both `*pgxpool.Pool` and
`pgx.Tx` work. `pgq.One` returns the only row, or `pgx.ErrNoRows` if there is
none.

## Migrations

The schema comes from the `.sql` files in the nearest directory named
`migrations`, looking in the calling package's directory and the four above
it. Files are read in name order, so name them so they sort in the order they
apply (`0001_...sql`, `0002_...sql`, ...).

## Statements

`SELECT` (with joins, subqueries, `GROUP BY`, `ORDER BY`, `LIMIT`, `OFFSET`,
and `FOR UPDATE`), `INSERT` (with `ON CONFLICT`), `UPDATE`, and `DELETE`,
each with `RETURNING`. A `${value}` is a parameter: it is sent as `$1`, `$2`,
and so on. A parameter for a column that can be NULL can also be a pointer,
and columns on the right of a `LEFT JOIN` come back as pointers.

## Column types

| PostgreSQL               | Go          |
| ------------------------ | ----------- |
| `uuid`                   | `uuid.UUID` |
| `text`, `varchar`, enum  | `string`    |
| `smallint`               | `int16`     |
| `integer`                | `int32`     |
| `bigint`                 | `int64`     |
| `real`                   | `float32`   |
| `double precision`       | `float64`   |
| `boolean`                | `bool`      |
| `timestamptz`, `timestamp` | `time.Time` |
| `date`                   | `time.Time` |
| `jsonb`, `json`, `bytea` | `[]byte`    |
| `T[]`                    | slice of T  |

Nullable columns use pointers to the above, except slices.

## Development

You need Go 1.24.6 or later. `script/forgo` builds the pinned ForGo
toolchain from source the first time it runs and runs it after that.

```sh
script/forgo fmt ./...
script/forgo vet ./...
script/forgo test ./...
```

The database tests in `pgqtest` need a PostgreSQL database and skip without
one:

```sh
TEST_DATABASE_URL=postgres://localhost/forgo_pgq_test script/forgo test ./...
```

## License

BSD 3-Clause. See [LICENSE](LICENSE).
