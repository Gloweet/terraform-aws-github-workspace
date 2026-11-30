# Daily personal check

Read `AGENTS.md` at the repository root first; it defines the business rules and
the privacy constraints for this agent.

Then run today's routine:

1. **Budget** - inspect the budget and recent transactions through the Actual
   Budget MCP server (`ACTUAL_MCP_TOKEN`). Flag unusual spend, missing
   categories, expected recurring charges and transfers that should not count as
   expenses (CCP Banque Postale -> CCP Revolut).
2. **Email** - check Gmail through himalaya in read-only mode. Extract bank
   alerts, invoices and subscription renewals. Creating drafts is allowed; never
   send, delete or move messages, and never configure SMTP.
3. **Alerts** - post a concise summary to the Discord budget webhook
   (`DISCORD_BUDGET_WEBHOOK`) only when there is something actionable (anomaly,
   budget threshold, renewal). Do not log financial data or email content.
4. **Report** - write what you checked, what you found and what you changed.
   Actual Budget writes are allowed only after an explicit confirmation step; if
   nothing needs changing, say so and change nothing.

Keep the summary short. Do not print secrets.
