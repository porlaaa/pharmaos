# PharmaOS database work

## Backend

Maintain the NestJS modular monolith in backend/. Use parameterized pg queries and transaction-local actor, tenant and branch context with the non-owner role. Keep authorization and Zod validation on the server. Require idempotency for business writes and use decimal strings. Do not accept client-supplied sale prices, approval identities or QR payment confirmation. Preserve all ledger triggers and history.

Never run backend/local.sql or demo setup against a shared or cloud database. Keep environment secrets out of logs, collections and Git. From backend run npm run lint, npm run typecheck, npm test and npm run spec. Regenerate OpenAPI, Postman and docs/api-reference.md from routes and update docs/BACKEND_FINAL_REPORT.md when changing coverage.

Maintain Thai-first retail and wholesale pharmacy operations across 2–5 branches and central stock. Keep modules in one PostgreSQL database. Use snake_case, org-scoped foreign keys, UUIDs, timestamptz, NUMERIC money in THB and explicit base quantities. Preserve stock and audit history. Never infer regulatory compliance.

AWS ap-southeast-2 uses an Ubuntu EC2 gateway to private RDS. Verify the pinned SSH host, instance identity and official regional CA with verify-full. Use only interactive authentication or an approved secret provider. Keep keys, connection files, reports and dumps out of Git and logs. Require a dedicated verified inspection role. Do not change network access, IAM, roles, live data or resources without approval.

Inspect before designing live deltas. Never truncate, reset, drop existing tables or destroy test data. Require a reviewed incremental plan, backup, restore rehearsal, approval of exact checksums, transaction and lock budgets, validations and recovery instructions. Do not run local bootstrap or seeds on RDS.

Edit database/scripts/model.txt and source SQL, rebuild with Python, then run npm test on isolated Windows PostgreSQL. Review changes in generated SQL, dictionary, ERDs and validation report. Preserve actual reports. Test retries, concurrent stock, branch boundaries, blocked lots, financial rounding and rollback. Report unverified behavior explicitly in Thai.
