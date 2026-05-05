# NSW Policy Agent — Approved Knowledge Sources

This document lists all approved knowledge source URLs for the NSW Policy Agent, with depth analysis and coverage notes.

---

## Active Knowledge Sources

| # | URL | Covers | Path Depth | Status |
|---|-----|--------|-----------|--------|
| 1 | `https://www.ipc.nsw.gov.au/` | IPC NSW home — overview of all supported legislation (PPIP Act, HRIP Act, GIPA Act, GIIC Act) | 0 | ✅ Active |
| 2 | `https://www.ipc.nsw.gov.au/privacy` | PPIP Act 1998 & HRIP Act 2002 — personal and health information handling for NSW agencies incl. LGAs | 1 | ✅ Active |
| 3 | `https://www.ipc.nsw.gov.au/information-access` | GIPA Act 2009 — public access to government information, formal/informal access applications | 1 | ✅ Active |
| 4 | `https://www.oaic.gov.au/` | OAIC — federal privacy context, state/territory comparisons, Australian Privacy Principles (APPs) | 0 | ✅ Active |
| 5 | `https://www.olg.nsw.gov.au/` | Office of Local Government NSW — practical tools and frameworks for council operations | 0 | ✅ Active |
| 6 | `https://www.olg.nsw.gov.au/councils` | OLG NSW councils — governance, financial management, compliance, Local Government Act 1993 guidance | 1 | ✅ Active |
| 7 | `https://www.ombo.nsw.gov.au/` | NSW Ombudsman — complaints handling, maladministration, Public Interest Disclosures | 0 | ✅ Active |

---

## Replaced / Removed URLs

The following URLs were originally proposed but cannot be used as knowledge sources in Copilot Agent Builder due to path depth (>2 levels) or HTTP access restrictions.

| Original URL | Reason Removed | Replaced By |
|---|---|---|
| `https://www.oaic.gov.au/privacy/privacy-legislation/state-and-territory-privacy-legislation#section-new-south-wales` | 3 path levels + anchor fragment | `https://www.oaic.gov.au/` |
| `https://legislation.nsw.gov.au/view/html/inforce/current/act-1998-133` | 5 path levels + HTTP 403 (crawler blocked) | `https://www.ipc.nsw.gov.au/privacy` |
| `https://legislation.nsw.gov.au/view/html/inforce/current/act-2002-071` | 5 path levels + HTTP 403 (crawler blocked) | `https://www.ipc.nsw.gov.au/information-access` |

---

## Note on legislation.nsw.gov.au

The full text of NSW Acts is published at `legislation.nsw.gov.au`, but the **entire domain returns HTTP 403** for all programmatic/crawler access. There is no public API.

**Workaround — upload Acts as files:** Download the Act as a PDF from `legislation.nsw.gov.au` in your browser and upload it directly into the agent's knowledge base in Copilot Studio. File uploads bypass URL crawling entirely.

Steps:
1. Go to `legislation.nsw.gov.au` in your browser
2. Find the Act and download the current in-force PDF
3. In Copilot Studio → your agent → **Knowledge** → **Add knowledge** → **Files**
4. Upload the PDF — the agent can then answer questions directly from that text

Recommended Acts to upload: *Local Government Act 1993*, *Environmental Planning and Assessment Act 1979*, *Local Government (General) Regulation 2021*.

---

## Note on gazette.nsw.gov.au

The NSW Government Gazette is relevant to local council operations (council notices, appointments, plan amendments). However, `gazette.nsw.gov.au` requires login to view actual notices — the public page contains no substantive content. Not currently usable as a knowledge source.

---

## URL Depth Rules (for future additions)

Copilot Agent Builder only supports knowledge source URLs with **at most 2 path segments** after the domain.

| Format | Example | Supported? |
|--------|---------|-----------|
| `domain.com/` | `olg.nsw.gov.au/` | ✅ Yes (depth 0) |
| `domain.com/section` | `ipc.nsw.gov.au/privacy` | ✅ Yes (depth 1) |
| `domain.com/section/page` | `olg.nsw.gov.au/councils/governance` | ✅ Yes (depth 2) |
| `domain.com/a/b/c` | `legislation.nsw.gov.au/view/html/inforce` | ❌ No (depth 3+) |
| URLs with `#anchor` fragments | `oaic.gov.au/privacy/...#section-nsw` | ❌ No |

> **Note:** Even if a URL is within the depth limit, the target site must allow crawler access (no HTTP 403/401 blocks). Always verify a URL is reachable before adding it.

---

## Suggested Future Sources (not yet validated)

| URL | Covers | Depth | Validated? |
|-----|--------|-------|-----------|
| `https://www.ipc.nsw.gov.au/resources` | IPC factsheets, guides, and checklists | 1 | ❓ Check |
| `https://www.ipc.nsw.gov.au/training` | IPC training materials for agencies | 1 | ❓ Check |
| `https://www.olg.nsw.gov.au/community` | Community engagement guidance for councils | 1 | ❓ Check |
| `https://www.planning.nsw.gov.au/` | NSW Planning — EPA Act and planning policy | 0 | ❓ Check |
