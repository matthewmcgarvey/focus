.PHONY: test test-focus test-pg test-sqlite gen-pg gen-sqlite gen-all cleanup setup-sqlite

test: test-focus test-sqlite test-pg

test-focus:
	crystal spec spec/focus/ spec/generator/

test-pg:
	crystal spec spec/pg/

test-sqlite:
	crystal spec spec/sqlite/

gen-pg:
	crystal run spec/support/cli_postgis.cr -- run -s postgres -d postgres://postgres:postgres@localhost:5432/test -o spec/fixtures/pg/gen/
	crystal run spec/support/cli_postgis.cr -- run -s postgres -d postgres://postgres:postgres@localhost:5432/test -o spec/fixtures/pg/gen/ --schema=inventory

gen-sqlite:
	crystal run src/cli.cr -- run -s sqlite -d sqlite3://spec/support/test.db -o spec/fixtures/sqlite/gen/

gen-all: gen-pg gen-sqlite

cleanup:
	docker compose down -v

setup-sqlite:
	sqlite3 spec/support/test.db < spec/support/init-sqlite-data.sql
