# HTDC CMS & Visual Builder — Implementation Plan

## Non-negotiable design freeze

The existing public website is the visual source of truth. Do not redesign or restyle it while implementing the CMS.

The following must remain visually unchanged unless the owner explicitly authorizes a separate design change:
- Existing HTML structure and section order on the public homepage
- Typography, font loading, font sizes, weights, line heights, and text treatments
- Colors, gradients, borders, shadows, spacing, responsive breakpoints, and component styling
- Header, navigation, cards, buttons, animations, transitions, gallery, footer, and dark/light mode
- Existing desktop and mobile appearance, SEO metadata, structured data, and performance optimizations

The CMS may change where editable content is read from, but it must not change the presentation layer. Builder controls must only offer approved content blocks and existing design tokens. No arbitrary CSS, font, color, or style editor.

## Repository and release safety

- Production branch: `main` (do not modify directly during development).
- Development branch: `cms-foundation`.
- Keep GitHub Pages production deployment attached to `main`.
- Develop and test the CMS separately; merge only after visual regression, security, accessibility, and functional checks pass.
- Preserve the current static homepage as a working fallback until the dynamic content layer has been verified.

## Current architecture observed

- Single-page static HTML site in `index.html`.
- Tailwind CSS is compiled to `assets/tailwind.min.css`.
- GitHub Pages hosts the public site.
- GitHub Actions already build Tailwind, optimize images, and run Lighthouse CI.
- Public page contains fixed sections for leadership, people, notices, services, about, academics, facilities, gallery, admissions, location, and contact.
- The current public site must remain usable if the CMS service is unavailable.

## Recommended architecture

1. **Public frontend:** keep the current HTML/CSS design and existing components. Add a small content adapter that can read published content from the database and fall back to the existing embedded/static content if the service is unavailable.
2. **Backend:** Supabase for authentication, Postgres database, and image storage. Do not put service-role keys or secrets in public JavaScript.
3. **Admin area:** a separate `/admin/` route, protected by Supabase Auth and server-enforced database/storage policies. Only explicitly allowlisted administrator accounts may write.
4. **Content model:** structured records for notices, pages, page sections/blocks, staff, academic programs, gallery items, and site settings. Store content separately from visual styles.
5. **Visual Builder:** compose pages from a finite set of approved HTDC blocks/templates. Allow editing text, images, links, ordering, and visibility; do not expose arbitrary CSS or typography controls.
6. **Publishing:** draft → preview → publish, with revision history and rollback. Public frontend reads published records only.
7. **Media:** private admin upload workflow with public read access only for published/approved media. Validate file type and size.
8. **Operations:** document database migrations, backup/export, environment configuration, and service outage fallback.

## Proposed content entities

- `site_settings`: bilingual global labels and contact/site details.
- `notices`: bilingual title/summary, publish date, category, source URL, attachment URL, status, sort order.
- `pages`: slug, bilingual title/meta, status, revision metadata.
- `page_blocks`: page ID, approved block type, structured bilingual content, sort order, visibility.
- `staff`: bilingual name/role/bio, image, sort order, status.
- `programs`: bilingual title/description, level, details, links, status.
- `gallery_items`: image, bilingual alt/caption, category, sort order, status.
- `revisions`: immutable snapshots and editor/time metadata.

## Security requirements

- Enable Row Level Security on every exposed table.
- Public/anonymous users can select only published public content.
- Only authenticated, explicitly authorized admins can insert/update/delete.
- Storage policies must restrict uploads and mutations to authorized admins.
- Never use a Supabase service-role key in browser code.
- Validate inputs and uploads; sanitize rich text/URLs; avoid arbitrary HTML execution.
- Do not create a default password or hard-code credentials in the repository.

## Implementation phases

1. **Foundation (current):** preserve production, create isolated branch, document design contract and architecture.
2. **Backend setup:** owner creates Supabase project and admin account; add schema migrations and RLS policies. Secrets/configuration are added through secure project settings, never committed.
3. **Read-only integration:** connect one low-risk content type (notices) with static fallback; compare screenshots at mobile and desktop widths.
4. **Admin content management:** authentication, dashboard, notices, media, staff, programs, and page metadata.
5. **Visual Builder:** approved blocks/templates, ordering, preview, draft/publish, revisions.
6. **Hardening:** security review, accessibility, performance, outage fallback, backup/export, visual regression.
7. **Release:** pull request review, staging validation, then explicit merge to `main`.

## Acceptance criteria

- No unintended visual differences on the current homepage at mobile, tablet, and desktop widths.
- Existing fonts, copy styling, colors, animations, responsive layout, SEO, and accessibility remain intact.
- Public pages still render from fallback data if Supabase is offline.
- Anonymous visitors cannot write or access drafts.
- Unauthorized users cannot administer content or upload files.
- Admin changes appear publicly only after publishing.
- A previous published revision can be restored.
- GitHub Pages production is not changed until the owner approves the tested release.

## External setup still required

A Supabase project and an administrator identity must be created/authorized by the site owner. This repository connection cannot create or access the owner's Supabase account, and no credentials should be requested in chat or committed to Git.
