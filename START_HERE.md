# Start here — GitHub setup

This repository is already initialized. Clone it, then work from a feature branch rather than reinitializing Git.

```bash
git clone https://github.com/YOUR-ORGANIZATION/YOUR-REPOSITORY.git
cd YOUR-REPOSITORY
git switch -c feature/task-name
```

These commands work in Git Bash, Ubuntu, and modern PowerShell with Git installed. Replace the URL and branch name as appropriate.

Before the first working session:

1. Read [README.md](README.md) and [CONTRIBUTING.md](CONTRIBUTING.md).
2. Confirm team assignments in [TEAM.md](TEAM.md).
3. Follow [docs/SETUP_LINUX.md](docs/SETUP_LINUX.md) for the shared toolchain.
4. Put the unchanged source CSV in `data/raw/`; raw and generated data are intentionally ignored.
5. Run `python scripts/check_repository.py` before opening a pull request.

Never commit passwords, `.env` files, database credentials, raw data, or a KNIME export containing stored credentials.
