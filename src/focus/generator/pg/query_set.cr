class Focus::PG::QuerySet < Focus::Generator::QuerySet
  getter db : Focus::DBConn

  def initialize(@db)
  end

  def get_schema(schema : String) : Focus::Generator::Metadata::Schema
    tables_metadata = get_tables_metadata(schema, Focus::Generator::QuerySet::TableType::BaseTable)
    views_metadata = get_tables_metadata(schema, Focus::Generator::QuerySet::TableType::ViewTable)
    enums_metadata = get_enums_metadata(schema)
    Focus::Generator::Metadata::Schema.new(schema, tables_metadata, views_metadata, enums_metadata)
  end

  # table_type can be "table" or "view"
  def get_tables_metadata(schema_name : String, table_type : Focus::Generator::QuerySet::TableType) : Array(Focus::Generator::Metadata::Table)
    query = <<-SQL
      SELECT table_name, obj_description((quote_ident(table_schema)||'.'||quote_ident(table_name))::regclass) AS table_comment
      FROM information_schema.tables
      WHERE table_schema = $1 AND table_type = $2
      ORDER BY table_name;
      SQL

    table_names_and_comments = db.query_all(query, args: [schema_name, table_type.to_sql], as: {String, String?})
    tables = table_names_and_comments.map { |(table_name, comment)| Focus::Generator::Metadata::Table.new(table_name, comment).as(Focus::Generator::Metadata::Table) }
    tables.concat(get_materialized_views(schema_name)) if table_type.view_table?

    tables.each do |table|
      table.columns = get_table_columns_metadata(db, schema_name, table.name)
    end

    tables
  end

  def get_materialized_views(schema_name : String) : Array(Focus::Generator::Metadata::Table)
    query = <<-SQL
      SELECT matviewname AS "table.name"
      FROM pg_matviews
      WHERE schemaname = $1;
      SQL

    table_names = db.query_all(query, args: [schema_name], as: String)
    table_names.map { |table_name| Focus::Generator::Metadata::Table.new(table_name) }
  end

  def get_table_columns_metadata(db : Focus::DBConn, schema_name : String, table_name : String) : Array(Focus::Generator::Metadata::Column)
    query = <<-SQL
        select
            attr.attname as "column.Name",
            col_description(attr.attrelid, attr.attnum) as "column.Comment",
            exists(
                select 1
                from pg_catalog.pg_index indx
                where attr.attrelid = indx.indrelid and attr.attnum = any(indx.indkey) and indx.indisprimary
            ) as "column.IsPrimaryKey",
            not attr.attnotnull as "column.isNullable",
            attr.attgenerated = 's' as "column.isGenerated",
            attr.atthasdef as "column.hasDefault",
            (case when tp.typcategory = 'A' then greatest(1, attr.attndims) --cockroach num dims fix
                  else 0
                end) as "dataType.dimensions",
            (case coalesce(elem.typtype, tp.typtype)
                when 'b' then 'base'
                when 'd' then 'base'
                when 'e' then 'enum'
                when 'r' then 'range'
                end) as "dataType.Kind",
            (case when tp.typtype = 'd' then (select pg_type.typname from pg_catalog.pg_type where pg_type.oid = tp.typbasetype)
                  when tp.typcategory = 'A' then elem.typname
                  else tp.typname
                end) as "dataType.Name",
            false as "dataType.isUnsigned"
        from pg_catalog.pg_attribute as attr
            join pg_catalog.pg_class as cls on cls.oid = attr.attrelid
            join pg_catalog.pg_namespace as ns on ns.oid = cls.relnamespace
            join pg_catalog.pg_type as tp on tp.oid = attr.atttypid
      left join pg_catalog.pg_type elem ON tp.typelem = elem.oid -- only for arrays
        where
            ns.nspname = $1 and
            cls.relname = $2 and
            not attr.attisdropped and
            attr.attnum > 0
        order by
            attr.attnum;
      SQL
    db.query_all(query, args: [schema_name, table_name]) do |result|
      Focus::Generator::Metadata::Column.new(
        name: result.read(String),
        comment: result.read(String?),
        primary_key: result.read(Bool),
        nullable: result.read(Bool),
        generated: result.read(Bool),
        has_default: result.read(Bool),
        data_type: Focus::Generator::Metadata::Column::DataType.new(
          dimensions: result.read(Int32),
          kind: result.read(String),
          name: result.read(String),
          unsigned: result.read(Bool)
        ),
      )
    end
  end

  def get_enums_metadata(schema_name : String) : Array(Focus::Generator::Metadata::Enum)
    query = <<-SQL
      SELECT t.typname, STRING_AGG(e.enumlabel, ', ')
      FROM pg_catalog.pg_type t
        JOIN pg_catalog.pg_enum e on t.oid = e.enumtypid
        JOIN pg_catalog.pg_namespace n ON n.oid = t.typnamespace
      WHERE n.nspname = $1
      GROUP BY t.typname
      ORDER BY t.typname;
      SQL
    results = db.query_all(query, args: [schema_name], as: {String, String})
    results.map do |result|
      Focus::Generator::Metadata::Enum.new(
        name: result[0],
        values: result[1].split(", ")
      )
    end
  end
end
