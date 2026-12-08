# Start here — GitHub setup

Extract the ZIP, open a terminal inside this folder, and create an empty GitHub repository named `cs469-king-county-warehouse` (private is recommended for coursework). Do not initialize the remote with a README.

```bash
 git init -b main
 git add .
 git status
 git commit -m "Initialize King County data warehouse project"
 git remote add origin https://github.com/YOUR-USERNAME/cs469-king-county-warehouse.git
 git push -u origin main
```

These commands work in Git Bash, Ubuntu and modern PowerShell with Git installed. Replace the URL. Invite teammates in GitHub Settings → Collaborators; create the issues in TEAM.md. If a repo already exists, clone it and copy the contents of this folder into the clone instead of reinitializing Git. Never commit passwords or a KNIME export containing stored credentials.

First working session: each teammate reads README, claims an issue and creates a feature branch. Agree on column names before implementing the workflow.
