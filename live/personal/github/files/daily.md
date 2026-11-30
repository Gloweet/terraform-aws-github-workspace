# Daily personal check

Read `AGENTS.md` at the repository root first; it defines the business rules and
the privacy constraints for this agent.

This is the unattended scheduled run, so make it **read-only**:

1. **Budget** - review the budget and recent transactions through the Actual
   Budget MCP server configured for this agent (`ACTUAL_MCP_URL` +
   `ACTUAL_MCP_TOKEN`). Flag
   unusual spend, missing categories, recurring charges and internal transfers
   that must not count as expenses (CCP Banque Postale -> CCP Revolut). Do not
   write; list the changes you propose.
2. **Email** - review Gmail in read-only mode through the himalaya CLI
   (`GOOGLE_EMAIL` + `GOOGLE_APP_PASSWORD`, IMAP) and extract bank alerts,
   invoices and subscription renewals. Creating drafts is allowed; never send,
   delete or move messages, and never configure SMTP.
3. **Alerts** — post a concise summary to the Discord budget webhook
   (`DISCORD_BUDGET_WEBHOOK`) only when there is something actionable (anomaly,
   budget threshold, renewal). Use `curl` with a non-default `User-Agent`
   (Discord returns 403 for Python urllib's default UA). Do not log financial
   data or email content.
4. **Report** - write what you checked, what you found and what you propose to
   change. The scheduled run itself changes nothing.

Keep the summary short. Do not print secrets.
