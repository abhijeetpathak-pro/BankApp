# BankApp Changes

## Security fixes

- Removed the hardcoded MySQL username/password from `DBConnection`.
- Added environment-based database configuration using `BANK_DB_URL`, `BANK_DB_USER`, and `BANK_DB_PASSWORD`.
- Replaced plaintext password comparison with PBKDF2-HMAC-SHA256 verification using a per-password random salt.
- Removed the password field from the `User` session model, so the password is not stored in the authenticated session object.
- Replaced plaintext demo passwords in `bankdb.sql` with PBKDF2 hashes.
- Added login input validation and session invalidation before creating a new authenticated session to reduce session-fixation risk.

## Transaction fixes

- Added positive/finite amount validation in the DAO layer.
- Made balance updates and transaction inserts atomic using JDBC transactions with commit/rollback.
- Added a database-level balance condition to withdrawals so concurrent requests cannot withdraw more than the available balance.
- Added JDBC statement resource handling with try-with-resources.

## Documentation

- Added `README.md` with setup instructions, environment variables, demo-account warning, and production limitations.

## Remaining production hardening

- Add CSRF tokens to state-changing forms.
- Use `BigDecimal` end-to-end for monetary values instead of `double` in the model and servlet layer.
- Add rate limiting/account lockout and audit logging.
- Add output encoding helpers for user-controlled values rendered in JSP.
- Use HTTPS and an external secrets manager in deployment.
