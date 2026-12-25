require "../sqlite_spec_helper"

describe "SQLite Insert" do
  it "inserts with simple values" do
    in_transaction do |conn|
      ids = Departments.insert(Departments.name, Departments.location)
        .values("r&d", "basement")
        .values("hr", "hawaii")
        .returning(Departments.id)
        .query_all(conn, as: Int32)
      ids.size.should eq(2)

      result = Departments.select(Departments.name).query_all(conn, String)
      result.should eq(["tech", "finance", "r&d", "hr"])
    end
  end

  it "inserts from query" do
    in_transaction do |conn|
      Departments.insert(Departments.name, Departments.location)
        .query(
          Departments.select(Departments.name, Departments.location)
            .where(Departments.id.eq(Focus::SQLite.int32(1))))
        .exec(conn)

      result = Departments.select(Focus::SQLite.count(Departments.id)).where(Departments.name.eq(Focus::SQLite.string("tech"))).query_one(conn, Int64)
      result.should eq(2)
    end
  end

  context "on conflict" do
    it "works with no passed columns" do
      in_transaction do |conn|
        stmt = Departments.insert(Departments.id, Departments.name, Departments.location)
          .values(1, "marketing", "Hong Kong")
          .on_conflict
          .do_nothing
        stmt.to_sql.should eq(formatted(<<-SQL))
          INSERT INTO departments (id, name, location)
          VALUES (?, ?, ?)
          ON CONFLICT DO NOTHING
          SQL
        stmt.exec(conn)

        department_names = Departments.select(Departments.name).query_all(conn, as: String)
        department_names.sort.should eq(["tech", "finance"].sort)
      end
    end
  end

  context "with conflict algorithms" do
    it "renders INSERT OR REPLACE and replaces a conflicting row" do
      in_transaction do |conn|
        statement = Departments.insert(Departments.id, Departments.name, Departments.location)
          .values(1, "engineering", "Shenzhen")
          .or_replace

        statement.to_sql.should eq(formatted(<<-SQL))
          INSERT OR REPLACE INTO departments (id, name, location)
          VALUES (?, ?, ?)
          SQL
        statement.exec(conn)

        Departments.select(Departments.name, Departments.location)
          .where(Departments.id.eq(Focus::SQLite.int32(1)))
          .query_one(conn, as: {String, String})
          .should eq({"engineering", "Shenzhen"})
      end
    end

    it "renders INSERT OR IGNORE and preserves a conflicting row" do
      in_transaction do |conn|
        statement = Departments.insert(Departments.id, Departments.name, Departments.location)
          .values(1, "engineering", "Shenzhen")
          .or_ignore

        statement.to_sql.should eq(formatted(<<-SQL))
          INSERT OR IGNORE INTO departments (id, name, location)
          VALUES (?, ?, ?)
          SQL
        statement.exec(conn)

        Departments.select(Departments.name, Departments.location)
          .where(Departments.id.eq(Focus::SQLite.int32(1)))
          .query_one(conn, as: {String, String})
          .should eq({"tech", "Guangzhou"})
      end
    end
  end
end
