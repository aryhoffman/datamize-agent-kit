#!/usr/bin/env bash
# A tiny example app. Runs in the empty workspace of each test.
set -e
mkdir -p src/app/orders src/lib docs
cat > package.json <<'X'
{ "name": "orders-app", "type": "module", "scripts": { "test": "node --test" } }
X
cat > AGENTS.md <<'X'
# Orders app
Staff see customer orders. Start: `npm run dev`, http://localhost:3000. Local database only. Test login: staff@example.test.
X
cat > src/lib/orders.js <<'X'
export const orderTotal = (lines) => lines.reduce((sum, line) => sum + line.price, 0);
export const orderTitle = (order) => `Order ${order.number}`;
X
cat > src/app/orders/page.jsx <<'X'
import { orderTitle, orderTotal } from "../../lib/orders.js";
export default function Orders({ orders }) {
  return (
    <main>
      <h1>Orders</h1>
      {orders.map((o) => <p key={o.id}>{orderTitle(o)}: {orderTotal(o.lines)}</p>)}
      <button type="button">Save</button>
    </main>
  );
}
X
git init -q && git add -A && git -c user.name=t -c user.email=t@example.test commit -qm start
