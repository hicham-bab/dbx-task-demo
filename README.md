# dbx-task-demo

A minimal dbt project designed to run on **Databricks native dbt tasks** (Lakeflow Jobs).

**Purpose:** Show a customer exactly where native dbt tasks hit a ceiling — and why that ceiling appears at the worst possible moment (the first Genie demo).

---

## What this project models

Standard e-commerce pipeline over the `enablement.ecommerce` raw tables:

```
raw_customers ──┐
raw_orders ─────┼──► stg_* ──► int_orders_with_payments ──► fct_orders
raw_order_items─┘                                        └──► dim_customers
raw_payments ───┘
```

Five staging models, one ephemeral intermediate, two mart tables, two singular tests.

---

## How to run on Databricks native dbt tasks

1. **Connect this repo** via Databricks → Repos (Settings → Git Folders → Add Git Folder)
2. **Create a Lakeflow Job** → Add Task → Task type: `dbt`
3. Set commands: `dbt deps`, `dbt build --target prod`
4. Set environment variables: `DBT_DATABRICKS_HOST`, `DBT_DATABRICKS_HTTP_PATH`, `DBT_DATABRICKS_TOKEN`
5. Reference `databricks/job_config.json` as a starting point for the full job spec

---

## The Demo: Where Native dbt Tasks Fall Short

### Step 1 — Run the job. It succeeds.

The job completes. You see a green checkmark in the Lakeflow Jobs UI.

**What you can see:**
- Job succeeded / failed (pass/fail only)
- Raw stdout log from dbt CLI

**What you cannot see:**
- Which models ran in what order (no DAG, no lineage graph)
- Which tests passed or failed individually
- Model-level run times
- Data freshness or row counts per model

---

### Step 2 — Break a test intentionally

Insert an orphan order item directly into the raw table:

```sql
INSERT INTO enablement.ecommerce.raw_order_items
  (order_item_id, order_id, product_id, quantity, unit_price)
VALUES (99999, 99999, 1, 1, 99.99);
```

Re-run the job. The `assert_no_orphan_order_items` test will fail.

**What Databricks shows you:**

```
Task 'dbt_build' failed.
Exit code: 1
```

Expand the logs. You will see something like:

```
Failure in test assert_no_orphan_order_items (tests/assert_no_orphan_order_items.sql)
  Got 1 result, configured to fail if != 0
```

**Questions a customer will ask:**
- Which model is upstream of this test?
- Is `fct_orders` or `stg_order_items` the problem?
- When did this start failing? (No run history per model — only per job)
- Who owns this model? (No owner metadata surfaced in the UI)

To answer any of these, you must leave the Databricks Jobs UI and either open the dbt project in a text editor or read raw log output. There is no clickable lineage, no test-to-model mapping in the UI, and no historical pass/fail trend per test.

---

### Step 3 — Try to ask Genie about the data

Go to Databricks AI/BI → Genie → Create Genie Space.

Add `enablement.dbx_task_demo.fct_orders` and `enablement.dbx_task_demo.dim_customers`.

Ask: **"What was total revenue last month?"**

Genie will query the tables and return a number — but the column `amount_paid` has no description. Genie will guess that this is revenue. Is it gross? Net? Does it include returned orders? Genie doesn't know because there are no column descriptions on these tables.

**Why there are no descriptions:**
- Native dbt tasks use dbt Core, which does not push `persist_docs` to Unity Catalog in Databricks without additional configuration
- Even with `persist_docs`, there is no Semantic Layer — Genie uses raw column names, not governed metric definitions
- Ask Genie: **"What is our return rate?"** — it will guess the denominator

Compare this to the dbt Cloud + Semantic Layer flow in the main `dbt-dbx-field-enablement` project.

---

## Feature Comparison: Native dbt Task vs dbt Cloud

| Capability | Native dbt Task | dbt Cloud |
|---|---|---|
| Run models on Databricks compute | Yes | Yes |
| DAG / lineage in the UI | No | Yes (Explorer) |
| Test results per model in the UI | No (log only) | Yes (Explorer) |
| Historical run trends per model | No | Yes |
| Column descriptions in Unity Catalog | Manual | Automatic (`persist_docs`) |
| dbt Semantic Layer | No (dbt Core only) | Yes |
| Genie with governed metrics | No | Yes (JDBC) |
| dbt MCP Server for AI dev tools | No | Yes |
| CI checks on pull requests | Manual (script) | Built-in (Slim CI) |
| Model ownership / access control | No | Yes (groups + access) |
| dbt Explorer search & impact analysis | No | Yes |

---

## The ceiling appears at week 5

A typical MVP timeline with native dbt tasks:

| Week | Activity | Native Task | dbt Cloud |
|---|---|---|---|
| 1 | Connect repo, run first model | Works | Works |
| 2 | Add staging + intermediate models | Works | Works |
| 3 | Add mart models + schema tests | Works | Works |
| 4 | Schedule daily job | Works | Works |
| **5** | **Demo Genie with governed metrics** | **Blocked** | **Works** |
| **6** | **Debug failing test in prod** | **Log archaeology** | **Explorer click** |

The native dbt task looks viable for four weeks. The ceiling only appears when the customer tries to do the things that justify the investment: governed Genie queries and observable production pipelines.

At that point, migrating from dbt Core to dbt Cloud requires:
- Re-connecting the project to dbt Cloud (not destructive, but takes time)
- Setting up environments and jobs from scratch in dbt Cloud
- Rebuilding any CI scripts as dbt Cloud CI jobs
- Training the team on Explorer

**Starting with dbt Cloud avoids this rework entirely.**

---

## Cleanup

Remove the orphan row inserted in Step 2:

```sql
DELETE FROM enablement.ecommerce.raw_order_items WHERE order_item_id = 99999;
```
