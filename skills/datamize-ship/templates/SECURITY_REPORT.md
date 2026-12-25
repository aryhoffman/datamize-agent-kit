# Security report: <feature or fix>

**Result: PASS | FAIL | BLOCKED**

Run <n>, <date>. Reviewed: changes since <commit>. Database: local, confirmed (<address>) | not reachable.

## Findings

### 1. <Critical | High | Medium | Low>: <what someone can do that they shouldn't>

- **Where:** <file:line>
- **Who and how:** <role, and the request or statement that does it>
- **Proof:** <the query you ran and what came back, or "from reading the code">
- **Rule:** <file › section, or "no rule covers it">
- **Fix:** <what to change>

## Who can do what

| Table, function or endpoint | Signed out | <Role> | <Role> | Checked by |
| --- | --- | --- | --- | --- |
| `<name>` | refused | own rows only | all rows | <query run or code read> |

## Already there

<Problems that existed before this change. They don't affect the result.>

## Not checked

<What and why.>
