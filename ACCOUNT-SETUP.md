V13 upgrade (existing V12 Supabase project)
1. In Supabase SQL Editor paste accounts.sql and Run. Do not rerun community.sql.
2. Enable email provider, keep email confirmation on. Set Authentication URL Configuration Site URL and allowed redirect to https://warship-fitness.vercel.app.
3. Upload all files to existing GitHub repository. This ZIP intentionally omits community-config.js; retain the existing configured file.
4. Test guest browsing, registration, confirmation, username collision, two accounts, backup and restore, and community write restrictions. Configure CAPTCHA and email delivery before broad launch.
Cloud uses versioned snapshots, not automatic record merging. On conflict export local backup before restoring cloud. Existing anonymous posts remain. Usernames are claimed after email confirmation, not reserved at signup. No live database or browser testing performed.
