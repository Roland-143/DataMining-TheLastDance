"""Validate repository structure and local Markdown links.

This is a fast scaffold check. It does not execute SQL or inspect binary project
artifacts.
"""

from pathlib import Path
import re
from urllib.parse import unquote


ROOT = Path(__file__).resolve().parents[1]

REQUIRED_FILES = (
    ".editorconfig",
    ".gitattributes",
    ".gitignore",
    "CONTRIBUTING.md",
    "README.md",
    "START_HERE.md",
    "TEAM.md",
    "data/documentation/DATA_DICTIONARY.md",
    "data/documentation/SOURCE_NOTES.md",
    "data/documentation/quality_scorecard.csv",
    "docs/DATA_QUALITY.md",
    "docs/REQUIREMENTS.md",
    "docs/SCHEMA_DESIGN.md",
    "docs/SETUP_LINUX.md",
    "docs/evidence/README.md",
    "final_submission/SUBMISSION_CHECKLIST.md",
    "knime/README.md",
    "presentation/PRESENTATION_OUTLINE.md",
    "report/REPORT_OUTLINE.md",
    "sql/01_staging.sql",
    "sql/02_snowflake.sql",
    "sql/03_cube.sql",
    "sql/04_load.sql",
    "sql/05_quality_checks.sql",
    "sql/06_olap.sql",
    "sql/07_reconciliation.sql",
    "sql/README.md",
    "tableau/README.md",
    "tests/README.md",
    "tests/smoke_test.sql",
)

REQUIRED_DIRECTORIES = (
    "data/raw",
    "data/processed",
    "docs/evidence",
    "knime/exports",
    "presentation/figures",
    "tableau/workbooks",
)

MARKDOWN_LINK = re.compile(r"(?<!!)\[[^]]*]\(([^)]+)\)")


def find_broken_local_links() -> list[str]:
    broken: list[str] = []
    for document in ROOT.rglob("*.md"):
        text = document.read_text(encoding="utf-8")
        for raw_target in MARKDOWN_LINK.findall(text):
            target = raw_target.strip().split(maxsplit=1)[0].strip("<>")
            if not target or target.startswith(("#", "http://", "https://", "mailto:")):
                continue
            path_text = unquote(target.split("#", 1)[0])
            if path_text and not (document.parent / path_text).exists():
                broken.append(f"{document.relative_to(ROOT)} -> {target}")
    return broken


def main() -> None:
    missing_files = [path for path in REQUIRED_FILES if not (ROOT / path).is_file()]
    missing_directories = [
        path for path in REQUIRED_DIRECTORIES if not (ROOT / path).is_dir()
    ]
    broken_links = find_broken_local_links()

    errors: list[str] = []
    if missing_files:
        errors.append("Missing files: " + ", ".join(missing_files))
    if missing_directories:
        errors.append("Missing directories: " + ", ".join(missing_directories))
    if broken_links:
        errors.append("Broken local Markdown links: " + ", ".join(broken_links))
    if errors:
        raise SystemExit("\n".join(errors))

    print(
        "Repository structure OK: "
        f"{len(REQUIRED_FILES)} files, {len(REQUIRED_DIRECTORIES)} directories"
    )
    if not list((ROOT / "knime/exports").glob("*.knwf")):
        print("TODO: Export the real KNIME workflow (not required for scaffold check).")


if __name__ == "__main__":
    main()
