# Shared community setup
1. Create a Supabase project. In Authentication settings enable anonymous sign-ins.
2. In SQL Editor run community.sql once on a new project.
3. Copy the project URL and public publishable (or legacy anon) key into community-config.js. Never use a service-role or secret key.
4. Upload the configured files to GitHub and deploy. Test posting and voting on two devices.
5. Moderate ideas and comments using Supabase Table Editor; edit idea status there. Before public launch configure CAPTCHA/rate limits and moderation. Anonymous sessions can be reset, so votes are unique per session identity, not per human. No fitness records are uploaded. The board currently loads the latest 100 ideas.
