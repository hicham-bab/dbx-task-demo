-- Assert: every order_item references a valid order in fct_orders.
-- Fails if raw_order_items contains rows that don't join to a known order.
-- When this test fails in Databricks native dbt tasks, the only output is
-- "Test failed" in the job run log. There is no visual lineage showing WHICH
-- model failed or WHY — you must manually dig through the run logs.

select
    oi.order_item_id,
    oi.order_id
from {{ ref('stg_order_items') }} as oi
left join {{ ref('fct_orders') }} as o
    on oi.order_id = o.order_id
where o.order_id is null
