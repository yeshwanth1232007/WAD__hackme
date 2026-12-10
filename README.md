# NexaBank — Online Banking Dashboard

Responsive student-project banking dashboard deployed on Vercel.

## Features
- Responsive desktop, tablet and mobile interface
- Supabase email/password sign-up and sign-in (after credentials are configured)
- User-specific profile, bank accounts and transaction history
- Database Row Level Security policies
- Transaction search/filter and demo transfer form

## Supabase setup
1. Create a Supabase project.
2. Open **SQL Editor → New query**, paste the contents of `supabase/schema.sql`, and run it.
3. Open **Project Settings → API** and copy the Project URL and anon/publishable key.
4. Edit `supabase-config.js` and replace `YOUR_SUPABASE_PROJECT_URL` and `YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY`.
5. Commit and push. Vercel will redeploy from the connected GitHub repository.

Only use the anon/publishable key in browser code. Never expose a service-role/secret key.

## Important demo limits
This is an educational prototype, not a real banking application. Demo transfers only add a transaction record; they do not move money or update a real bank balance. There is no bank connection, payment processing, or real account verification. Do not enter real banking credentials or financial data.
