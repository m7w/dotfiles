---@diagnostic disable undefined-global

return {
  s(
    { trig = "__for", desc = "dbt for" },
    fmta(
      [[
        {% for <> in <> %}
           <>
        {% endfor %}
	    ]],
      { i(1, "item"), i(2, "sequence"), i(3) }
    )
  ),
  s(
    { trig = "__if", desc = "dbt if" },
    fmta(
      [[
        {% if <> %}
          <>
        {% endif %}
      ]],
      { i(1, "expr"), i(2) }
    )
  ),
  s(
    { trig = "__macro", desc = "dbt macro" },
    fmta(
      [[
        {% macro <>(<>) %}
          <>
        {% endmacro %}
      ]],
      { i(1, "name"), i(2, "args"), i(3) }
    )
  ),
  s(
    { trig = "__config", desc = "dbt config" },
    fmta(
      [[
        {{
            config(
              materialized='<>'
            )
        }}

      ]],
      { i(1, "table") }
    )
  ),
  s(
    { trig = "__if_incremental", desc = "dbt if incremental macro" },
    fmta(
      [[
        {% if is_incremental() %}
          where <> >> (select max(<>) from {{ this }})
        {% endif %}

      ]],
      { i(1, "event_time"), rep(1) }
    )
  ),
}
