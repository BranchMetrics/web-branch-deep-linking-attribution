# Branch Web SDK Build and Release Documentation

Building, testing, staging and releasing the Web SDK all run in GitHub Actions.

## Building locally

Requires Node 24 and pnpm (the `flake.nix` dev shell provides both).

| Command | What it does |
|:--|:--|
| `pnpm run release` | Cleans `dist/` and builds it with Vite/Rolldown (`scripts/build.mjs`): `build.js` (readable), `build.min.js` (minified with Oxc) and `build.min.js.gz`. Fails if the gzipped bundle exceeds `size-budget.json`. |
| `pnpm test` | Unit tests (Vitest + jsdom) against `src/`. |
| `pnpm run test:min` | The same unit tests against `src/` modules minified with the production minifier. |
| `pnpm run test:bundle` | Checks the public contract of the built `dist/build.min.js`. Run `pnpm run release` first. |
| `pnpm run cover` | Unit tests with coverage. |
| `pnpm run format:check` / `pnpm run lint` | Biome formatting check, and Biome lint (errors fail; includes undeclared/unused variable checks in `src/`). |

## Versioning

The version is not bumped by hand. `.github/release/next-version.sh` computes the next version: it starts from the latest GitHub release and looks at the first line of every commit since then.

- Any commit containing `[major]` → major bump.
- Otherwise, any commit containing `[minor]` → minor bump.
- Otherwise → patch bump (so `[patch]`, `[other]` and untagged commits all release as a patch).

The `check-pr.yml` workflow checks that every pull request title has one of these tags. `deployment/write-versions.sh` writes the version into `package.json` and `src/core/config.js` before the release build, so the version in the repo is only a placeholder.

## On every pull request and push to main: Build

`.github/workflows/build.yml` runs the format check, lint, import cycle check, typecheck, unit tests (plain and minified), browser tests, a build, the bundle contract test, the behavior traces and the end-to-end tests. It has no credentials.

## On every push to main: Deploy staging

`.github/workflows/deploy-staging.yml` builds `dist/` and `example.html` (against `api.stage.branch.io`) with no credentials and runs the bundle contract test. Its `deploy` job then runs `.github/release/s3-staging.sh` in the `release` environment with the staging AWS role (`AWS_STAGING_ROLE_ARN`), which can write only these objects and which only this workflow on `main` can assume:

- `s3://branch-builds-usw2/web-sdk/branch-latest.min.js` and `branch.js`
- `https://cdn.branch.io/branch-staging-latest.min.js` and `example-staging.html` (CloudFront is invalidated)

To deploy `main` again, re-run the latest run of the workflow.

## Releasing: Release (manual)

Run the **Release** workflow (`.github/workflows/release.yml`) from the Actions tab against `main`. A `version` input replaces the computed version, for example to reset a bad release. It:

1. Computes the next version (see above).
2. Builds with no credentials: writes the version, builds `dist/`, runs the bundle contract test, builds `example.html` and packs the npm tarball.
3. Publishes the tarball to npm with trusted publishing (no stored token).
4. Uploads to the CDN with `.github/release/s3.sh`, then invalidates CloudFront for `branch-latest.min.js` and `example.html`:
   - `branch-v<version>.min.js`, `branch-latest.min.js` and `branch-latest.js`
   - `example.html`
5. Creates the GitHub release and tag for the version.

Steps 3 and 4 run in the `release` environment, which only `main` can use. They download what step 2 built and install nothing.

After a release, check that `https://cdn.branch.io/branch-v<version>.min.js` loads and that [npm](https://www.npmjs.com/package/branch-sdk) shows the new version.

## Documentation

Public integration docs live at [help.branch.io](https://help.branch.io/developers-hub/docs/web-sdk-overview). The JSDoc comments on the `branch.*` methods in `src/branch.js` are the in-code reference.
