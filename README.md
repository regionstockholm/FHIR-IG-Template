# Region Stockholm FHIR IG Template

This GitHub template provides a starting point for Region Stockholm FHIR Implementation Guides. It includes a sample FSH profile and instance, Swedish authoring pages, a Region Stockholm graphic profile, and GitHub Actions for validation, QA, branch builds, and release preparation.

## Repositories and responsibilities

| Repository | Responsibility |
|---|---|
| `regionstockholm/fhir-ig-template` | Starting point for new IG repositories. |
| `regionstockholm/fhir-graphic-profile` | Shared Region Stockholm styling for IG Publisher. |
| `regionstockholm/fhir-ig-workflows` | Reusable workflows and setup actions called by an IG repository. |
| `regionstockholm/pub` | Intended web root for published IG files. Release preparation does not access or modify this repository. |

Creating a repository from this template copies its files once. Later template changes are not automatically copied into existing IG repositories. Reusable workflow fixes can reach repositories that call the corresponding shared workflow version.

## Create and configure an IG

1. Select **Use this template** and create a repository under `regionstockholm`.
2. Replace the sample identity and content in `sushi-config.yaml`, `ig.ini`, `publication-request.json`, `input/fsh/`, and `input/pagecontent/`.
3. Keep the `id` in `sushi-config.yaml` consistent with the generated ImplementationGuide filename in `ig.ini`.
4. Choose a stable canonical URL. The intended Region Stockholm publication path is `https://pub.regionstockholm.se/fhir/implementationguide/<name>`, where `<name>` is the final path segment and matches the IG folder in `pub`.
5. Update the package link in `input/pagecontent/downloads.md` and the matching expected warning in `input/ignoreWarnings.txt`.
6. Confirm the GitHub Actions workflow permissions allow repository contents to be written. Branch builds deploy to the IG repository's `gh-pages` branch.
7. Enable GitHub Pages from `gh-pages` at the repository root after the first successful branch build.
8. Create a `develop` branch from `main` if using the recommended feature-branch workflow.

The template's current example identity (`regionstockholm.example.template`) and canonical URL are placeholders for the template itself. Give each new IG its own package id, canonical URL, display name, repository links, and content before publishing.

The graphic profile reference in `ig.ini` currently points to the `main` branch of `fhir-graphic-profile`. Use a release tag once that repository provides a versioned release.

## Workflows

The files in `.github/workflows/` define triggers and permissions. They call reusable workflows or the setup action in `regionstockholm/fhir-ig-workflows` at `@v1`; that version must be published in the workflow repository before these calls can run.

| Workflow | Trigger | Result |
|---|---|---|
| `validate.yml` | Pushes to branches other than `main`; pull requests | Runs SUSHI and stores generated FSH files as a short-lived artifact. |
| `pr-qa.yml` | Pull request opened, synchronized, or reopened | Builds the IG and posts a QA summary comment. Review the report even if the workflow job succeeds. |
| `publish.yml` | Push to `main`, `develop`, `feature/**`, or `support/**`; manual run | Builds the branch and deploys it to this repository's GitHub Pages. `main` uses the site root; other branches use `branches/<branch-slug>/`. |
| `cleanup.yml` | Branch deleted | Removes that branch's build from `gh-pages`. |
| `release.yml` | Version tag, or manual run | Builds and packages the IG in this repository. A tag creates a GitHub Release; a manual run creates workflow artifacts only. |

The default terminology server is FHIR R4. If an IG targets R5, update `tx-server` in `publish.yml`, `pr-qa.yml`, and `release.yml` to `https://tx.fhir.org/r5`.

## Release preparation and manual publication

The current release workflow is intentionally independent of `regionstockholm/pub`: it does not clone, read, write, or need credentials for that repository.

Before tagging:

1. Set the release version in `sushi-config.yaml`.
2. Add the corresponding change entry to `input/pagecontent/version-history.md`.
3. Set a new release description in `publication-request.json`. Choose `milestone` for the latest/current release or `working` for a version that should not replace the current one.
4. Pin dependencies to published package versions and check the IG build.
5. Run **Actions → Prepare IG release → Run workflow** on a branch if you want to inspect the generated artifact without creating a GitHub Release.

For a versioned release, create and push a tag exactly matching `version`, without a `v` prefix:

```bash
git tag -a 1.0.0 -m "1.0.0"
git push origin 1.0.0
```

The workflow checks the tag and release metadata, builds the IG, and creates a GitHub Release in the IG repository with:

- `<package-id>-<version>-publication.zip`, whose paths are rooted at `docs/fhir/implementationguide/<name>/` in `regionstockholm/pub`;
- `<package-id>-<version>.tgz`, the FHIR package; and
- the resolved `publication-request.json`.

For `milestone`, the ZIP contains both the version directory and a copy at the IG root; for `working`, it contains only the version directory. Download the ZIP, review its contents, and unpack it at the root of a checkout of `regionstockholm/pub`. Commit the changes there, or coordinate with that repository's maintainers if you do not have write access.

This manual handoff only adds the generated static files. It does **not** generate or update a version-history `package-list.json`, `history.html`, a catalog entry, or external FHIR registry records. Those publication tasks need to be agreed and implemented separately. The longer-term goal is to automate the handoff/publication to `pub` once the required repository ownership and access are arranged.

## Local development

Prerequisites: Git, Node.js 20+, Java 17+, Ruby, and Jekyll.

```bash
npm install -g fsh-sushi
gem install jekyll
mkdir -p input-cache
curl -fsSL https://github.com/HL7/fhir-ig-publisher/releases/latest/download/publisher.jar \
  -o input-cache/publisher.jar

sushi .
java -jar input-cache/publisher.jar -ig ig.ini
```

The rendered IG is in `output/`. Generated files and the publisher cache are ignored by Git; do not commit them.

## Repository structure

```text
.github/
  ISSUE_TEMPLATE/          Issue forms for defects and change proposals
  workflows/               Triggers and calls to shared workflows
  pull_request_template.md Review and release checklist
docs/                      Swedish guidance on versioning and publication
publication-request.json   Description and mode for the next release
sushi-config.yaml          IG metadata, dependencies, pages, and menu
ig.ini                     IG Publisher configuration
input/
  fsh/profiles/            FHIR profile definitions
  fsh/examples/            Example instances
  pagecontent/             IG narrative pages
  includes/                IG navigation menu
```
