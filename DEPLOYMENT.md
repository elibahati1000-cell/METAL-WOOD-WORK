# METAL&WOOD WORKS — Vercel deployment
1. Create a private GitHub repository. Upload the contents of this folder (including hidden configuration files). Never upload a real .env file.
2. Create a Supabase project at https://supabase.com/dashboard. Open SQL Editor, paste database.sql and run once in a fresh project.
3. Authentication > Users > Add user: create your administrator email and a strong unique password; confirm the user. Disable public signups in Authentication settings. Each account has isolated records; this is a single-owner application, not a shared staff workspace.
4. In Supabase project settings/API keys copy Project URL and publishable (or legacy anon) key. Never use service_role or secret key in browser variables.
5. At https://vercel.com/new import your private GitHub repository. Select Next.js, Node 22 if available. Add NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY as environment variables for Production (and Preview if needed). Deploy. Use a commercial-eligible Vercel plan; verify current prices and terms.
6. Open the assigned HTTPS URL, sign in, add a test customer and product, create a quotation, convert it, record a partial payment and download PDF. Verify totals, reload persistence, and verify a separate test account cannot read another account's records. Remove test data via database admin only after checking dependencies.
7. Configure Supabase backups and test restoration before using real customer data. Keep credentials private. Review database permissions and security before production. Use the browser's PDF viewer to print downloaded invoices.

Local development: install Node.js 22, copy .env.example to .env.local and fill values, run npm install then npm run dev. Open http://localhost:3000. Run npm run build before deployment. Commit the generated package-lock.json after installation.

Limitations: no live deployment/build/database integration tests were performed here. No shared staff accounts, automatic backups, tax authority integration, email delivery, invoice editing/voiding, or custom logo artwork. Dashboard provides basic aggregate reporting. Business settings changes affect regenerated PDFs for older documents. Source includes company contact and bank details; keep repository private. No VAT charged. Confirm local invoicing requirements separately.
