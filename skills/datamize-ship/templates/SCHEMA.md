# <Feature name>: data

## In plain language

<A few sentences: what is stored and how the pieces relate. "A family has many children. An event can have many families.">

## Tables

Every table also has the standard columns (`id`, `created_at`, `updated_at`, `deleted_at`) unless the app has a recorded exception.

### `<table_name>` (new | changed)

<One line: one row is one …>

| Column | Type | Required | Meaning |
| --- | --- | --- | --- |
| `<name>` | text | yes | <in the customer's words> |

## Choice lists

| List | Starting values |
| --- | --- |
| `<lookup_table>` | <values> |

## Who can see and change what

| Table | <Role> | <Role> |
| --- | --- | --- |
| `<table>` | see and change | see own only |

## Actions that change more than one table

| Action | What it does | Who |
| --- | --- | --- |
| `<rpc_name>` | <in one line> | <role> |

## Left to people

<Clashes the app warns about but doesn't block.>

## Existing data

<What happens to rows that already exist, or "Nothing changes for existing rows.">
