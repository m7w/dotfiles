return {
  settings = {
    yaml = {
      keyOrdering = false,
      schemaStore = {
        -- You must disable built-in schemaStore support if you want to use
        -- this plugin and its advanced options like `ignore`.
        enable = false,
        -- Avoid TypeError: Cannot read properties of undefined (reading 'length')
        url = {
          "https://raw.githubusercontent.com/compose-spec/compose-spec/master/schema/compose-spec.json",
          "https://raw.githubusercontent.com/dbt-labs/dbt-jsonschema/main/schemas/latest/dbt_project-latest.json",
          "https://raw.githubusercontent.com/dbt-labs/dbt-jsonschema/main/schemas/latest/dbt_yml_files-latest.json",
          "https://github.com/databricks/cli/releases/latest/download/jsonschema.json",
        },
      },
      schemas = require("schemastore").yaml.schemas(),
    },
  },
}
