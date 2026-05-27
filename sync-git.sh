#!/bin/bash

# =========================================================
# Professional Git Automation Script
# =========================================================

# ---------- COLORS ----------
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}=================================================${NC}"
echo -e "${CYAN}            PROFESSIONAL GIT SYNC TOOL${NC}"
echo -e "${CYAN}=================================================${NC}"
echo ""

# ---------- VERIFY GIT ----------
if [ ! -d .git ]; then
    echo -e "${RED}[ERROR] Not a Git repository.${NC}"
    exit 1
fi

# ---------- CURRENT BRANCH ----------
BRANCH=$(git branch --show-current)

if [ -z "$BRANCH" ]; then
    BRANCH="main"
fi

echo -e "${BLUE}[INFO] Branch:${NC} $BRANCH"
echo -e "${BLUE}[INFO] Time:${NC} $(date)"
echo ""

# ---------- CHECK IF FIRST COMMIT ----------
HAS_COMMITS=$(git rev-parse --verify HEAD >/dev/null 2>&1; echo $?)

# ---------- PULL ----------
if [ "$HAS_COMMITS" -eq 0 ]; then
    echo -e "${BLUE}[STEP 1] Pulling latest changes...${NC}"

    git pull origin "$BRANCH"

    if [ $? -ne 0 ]; then
        echo -e "${YELLOW}[WARNING] Pull skipped or failed.${NC}"
    else
        echo -e "${GREEN}[SUCCESS] Pull completed.${NC}"
    fi

    echo ""
fi

# ---------- ADD FILES ----------
echo -e "${BLUE}[STEP 2] Staging files...${NC}"

git add -A

if [ $? -ne 0 ]; then
    echo -e "${RED}[ERROR] Failed to stage files.${NC}"
    exit 1
fi

echo -e "${GREEN}[SUCCESS] Files staged.${NC}"
echo ""

# ---------- CHECK FOR STAGED CHANGES ----------
git diff --cached --quiet

if [ $? -eq 0 ]; then
    echo -e "${YELLOW}[INFO] No changes to commit.${NC}"
    exit 0
fi

# ---------- COMMIT MESSAGE ----------
DEFAULT_COMMIT="Auto update - $(date '+%Y-%m-%d %H:%M:%S')"

read -p "Enter commit message (leave empty for default): " COMMIT_MSG

if [ -z "$COMMIT_MSG" ]; then
    COMMIT_MSG="$DEFAULT_COMMIT"
fi

echo ""
echo -e "${BLUE}[STEP 3] Creating commit...${NC}"

git commit -m "$COMMIT_MSG"

if [ $? -ne 0 ]; then
    echo -e "${RED}[ERROR] Commit failed.${NC}"
    exit 1
fi

echo -e "${GREEN}[SUCCESS] Commit created.${NC}"
echo ""

# ---------- PUSH ----------
echo -e "${BLUE}[STEP 4] Pushing to remote...${NC}"

git push -u origin "$BRANCH"

if [ $? -ne 0 ]; then
    echo -e "${RED}[ERROR] Push failed.${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}=================================================${NC}"
echo -e "${GREEN}           GIT SYNCHRONIZATION COMPLETE${NC}"
echo -e "${GREEN}=================================================${NC}"
echo ""
echo -e "${GREEN}[SUCCESS] All operations completed successfully.${NC}"
echo ""

git status