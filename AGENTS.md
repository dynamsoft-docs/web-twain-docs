# AGENTS.md

Guidelines for AI assistants that create or update documentation in this repository.

## Scope

- Repository: `dynamsoft-docs/web-twain-docs` (Dynamic Web TWAIN documentation)
- Goal: accurate, consistent Markdown docs that match existing repo conventions.
- Keep each change focused on one topic. Avoid unrelated edits, formatting-only churn, and bulk timestamp updates.

## Branches and Pull Requests

- Branch from `preview` and open PRs against `preview`, not `master`, unless asked otherwise. `master` is the default branch, so set the PR base explicitly.
- `preview` is merged into `master` for release.
- Write commit messages in English.

## File Placement

- FAQ pages: `_articles/faq/`
- API reference: `_articles/info/api/`
- Guides: the best-matching section under `_articles/`, such as `introduction/`, `hello-world/`, `core-concepts/`, `general-usage/`, `extended-usage/`, `indepth/`, or `ai/`

When adding a page, also update the navigation:

- New FAQ: add it to the correct section of `_articles/faq/index.md`.
- New non-FAQ page: add it to `_data/full_tree.yml` (sidebar) and to the section's `index.md`, if the section has one. Also update `_articles/index.md` if related pages are listed there.

Sidebar paths omit `_articles` and end in `.html`, unlike links in page content:

```yaml
- name: Showing the Image Editor
  path: /general-usage/image-editor.html
```

Do not rename or move existing pages. Their paths are public URLs.

Do not add pages by hand to `llms.txt`, `llms-full.txt`, `articles.json`, `api.json`, or `sitemap-md.xml`. They are templates that list pages automatically.

## Frontmatter

Follow the existing files in the same folder.

### FAQ pages

```yaml
---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: <question>
keywords: Dynamic Web TWAIN, <topic keywords>
breadcrumbText: <same as title>
description: <same as title, or a concise variant>
date: YYYY-MM-DD HH:mm:ss +0000
last_modified: YYYY-MM-DD HH:mm:ss +0000
---
```

Write both timestamps in UTC with the `+0000` offset. When updating an existing FAQ, update `last_modified` and leave `date` unchanged.

### Other pages

```yaml
---
layout: default-layout
needAutoGenerateSidebar: true
title: <page title>
keywords: Dynamic Web TWAIN, <topic keywords>
breadcrumbText: <short breadcrumb label>
description: <concise summary>
---
```

Some of these pages also use `noTitleIndex: true`. Match nearby files.

## FAQ Structure

Use this structure for new FAQs. Do not restructure existing pages only to match it.

1. Category as H1, matching a section heading in `_articles/faq/index.md`, for example `# Error Troubleshooting` or `# Capture/Image Source`
2. Question as H2
3. Direct answer first
4. Steps or a code sample, if needed
5. Notes (`> [!NOTE]`) and related links, if needed

## Writing Style

- Be concise, technical, and specific.
- Use the product terms and API names already used in the docs.
- State the minimum version when an API or behavior is version-specific.
- Do not mention internal tickets, support cases, or customer details.
- Do not add comments about AI or the writing process to user-facing docs.

## Links

- In page content, use absolute internal links with the `.md` extension, for example `/_articles/info/api/WebTwain_IO.md#loadimageex`.
- Link methods and events to their API reference pages.
- Use external links only when necessary, and prefer official sources.

## Code Snippets

- Add a language tag to every fenced code block, for example `typescript` for API signatures, and `javascript`, `html`, or `shell` for examples.
- Keep snippets minimal but runnable.
- Name the WebTwain instance `DWTObject`.
- Use 4-space indentation in JavaScript, unless the surrounding page differs.

## Before Submitting

1. Verify every API name, parameter, and error code against `_articles/info/api/` or other pages in this repo.
2. If a claim cannot be verified in this repo, do not guess. Flag it in the PR description.
3. Check that all links and anchors resolve. To preview the site locally, see `scripts/README.md`.
4. Check that the navigation files listed under "File Placement" are updated.
5. Check that the diff contains only files related to the task, including any navigation files. Do not change `scripts/`, `.github/`, or `_config.yml` for a docs-only task unless asked.
