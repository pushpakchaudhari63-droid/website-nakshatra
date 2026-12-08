# Chaudhari Bandhu – Nakshatra Masale (Private Business Portal)

Private sales, production, customer, inventory, and report portal for **Nakshatra Masale (100g Ready to Cook Gravy)** — backed directly by a sorted `data/` folder inside this private GitHub repository and hosted on Vercel (zero external database, zero paid charges).

## Project Structure

- `index.html`, `css/`, `js/`, `assets/`: Application UI & client-side calculation/export engine
- `data/business-data.json`: Sorted business records (`customers` A–Z, `productions` newest first, `sales` newest first, `adjustments` newest first)
- `api/auth.js`: Private authentication (`OWNER_USERNAME`/`OWNER_PASSWORD` or `PRIVATE_ACCESS_KEY` via `?access=`) with signed `HttpOnly` cookie
- `api/data.js`: Authenticated endpoint that reads & commits sorted `data/business-data.json` directly in GitHub
- `api/forbidden.js` & `vercel.json`: Blocks public direct access to `/data/*` and sets `noindex, nofollow` security headers

## Vercel Environment Variables (Free Hobby Plan)

In your Vercel project → **Settings → Environment Variables**, add:

| Variable | Required | Purpose |
|---|---|---|
| `GITHUB_TOKEN` | Yes (for live auto-sync) | GitHub Fine-grained Personal Access Token with **Contents: Read & Write** on `pushpakchaudhari63-droid/NAKSHATRA-MASALE-WEB-` |
| `GITHUB_REPO` | Optional | Defaults to `pushpakchaudhari63-droid/NAKSHATRA-MASALE-WEB-` |
| `GITHUB_BRANCH` | Optional | Defaults to `main` |
| `PRIVATE_ACCESS_KEY` | Recommended | Secret key for one-click private link (`https://your-site.vercel.app/?access=YOUR_KEY`) |
| `OWNER_USERNAME` | Optional | Custom login username (overrides default) |
| `OWNER_PASSWORD` | Optional | Custom login password (overrides default) |
| `AUTH_SECRET` | Optional | Random secret string for signing session cookies |
