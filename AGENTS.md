# AGENTS.md — Standing Project Rules (Harvest Haven Flutter App)

Follow these rules in every session without exception:

1. **Never run `git commit`, `git push`, or `git merge`.** Leave all edits uncommitted on the active branch for the user to review and commit.
2. **Never run deploy or release publishing commands** (no store uploads, no CI/CD triggers, no signed production builds).
3. **Never touch production credentials or real servers** (no production URLs/secrets, no real network calls during tests).
4. **Tests run ONLY against fakes or mocked `Dio`:**
   - Keep `USE_FAKE_API=true` (fake-API mode) working for all widget/BLoC tests.
   - Add unit tests for every remote datasource using mocked `Dio` / `HttpClientAdapter`.
5. **Do not modify the Django backend repo (`harvest_haven_backend`)** during Flutter tasks.
6. **Work one feature area at a time:** finish tests, show a short summary, and wait for review before starting the next area.
