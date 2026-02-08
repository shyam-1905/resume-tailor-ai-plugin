#!/bin/bash

# Quick Start Script for Resume Tailor AI Plugin
# This script helps you test the plugin quickly

set -e

echo "🚀 Resume Tailor AI Plugin - Quick Start"
echo "========================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PLUGIN_DIR="$SCRIPT_DIR"

echo "Plugin directory: $PLUGIN_DIR"
echo ""

# Check if Claude Code is installed
if ! command -v claude &> /dev/null; then
    echo -e "${RED}❌ Claude Code is not installed${NC}"
    echo "Please install Claude Code first: https://claude.com/claude-code"
    exit 1
fi

echo -e "${GREEN}✅ Claude Code found: $(claude --version)${NC}"
echo ""

# Check plugin structure
echo "Checking plugin structure..."
echo ""

# Check required files
required_files=(
    ".claude-plugin/plugin.json"
    ".mcp.json"
    "skills/tailored-resume/SKILL.md"
    "skills/review-resume/SKILL.md"
    "skills/generate-document/SKILL.md"
    "skills/full-pipeline/SKILL.md"
    "skills/cover-letter/SKILL.md"
    "skills/ats-score/SKILL.md"
    "skills/resume-versions/SKILL.md"
    "data/resume-schema.json"
)

all_files_exist=true

for file in "${required_files[@]}"; do
    if [ -f "$PLUGIN_DIR/$file" ]; then
        echo -e "${GREEN}✅${NC} $file"
    else
        echo -e "${RED}❌${NC} $file - MISSING"
        all_files_exist=false
    fi
done

echo ""

# Check directories
required_dirs=(
    "data/versions"
    "skills/_internal"
)

for dir in "${required_dirs[@]}"; do
    if [ -d "$PLUGIN_DIR/$dir" ]; then
        echo -e "${GREEN}✅${NC} $dir/"
    else
        echo -e "${YELLOW}⚠️${NC}  $dir/ - Creating..."
        mkdir -p "$PLUGIN_DIR/$dir"
    fi
done

echo ""

if [ "$all_files_exist" = false ]; then
    echo -e "${RED}❌ Some required files are missing. Please check the structure.${NC}"
    exit 1
fi

# Test n8n endpoint (optional)
echo "Testing n8n endpoint connection..."
N8N_URL="https://n8n.yennashyamprasadreddy.com/mcp-server/http"
N8N_TOKEN="Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJjNzk2ZDFhNy00OTAwLTQxZjQtYTcwZC00OGI5NzQ1NDY5YmUiLCJpc3MiOiJuOG4iLCJhdWQiOiJtY3Atc2VydmVyLWFwaSIsImp0aSI6ImZlMjA5Nzk5LWNkODEtNGExOS05NzgyLWE3OTAwY2IzNWY0ZiIsImlhdCI6MTc3MDUxNjY4OH0.HqutAtTMcYji_pgfOeu2bQ0w39-QeAEzP-PNYdeZqfI"

if command -v curl &> /dev/null; then
    response=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$N8N_URL" \
        -H "authorization: $N8N_TOKEN" \
        -H "Content-Type: application/json" \
        -d '{"test": "connection"}' \
        --max-time 5 || echo "000")

    if [ "$response" -ge 200 ] && [ "$response" -lt 300 ]; then
        echo -e "${GREEN}✅ n8n endpoint is accessible (HTTP $response)${NC}"
    else
        echo -e "${YELLOW}⚠️  n8n endpoint returned HTTP $response${NC}"
        echo -e "${YELLOW}   Document generation may not work until n8n is configured${NC}"
    fi
else
    echo -e "${YELLOW}⚠️  curl not found, skipping n8n connectivity test${NC}"
fi

echo ""
echo "========================================"
echo -e "${GREEN}✅ Plugin structure is valid!${NC}"
echo "========================================"
echo ""

# Ask user if they want to launch Claude Code
echo "Would you like to launch Claude Code with this plugin now?"
echo ""
echo "1) Yes - Launch Claude Code with plugin"
echo "2) No - Show launch command and exit"
echo ""
read -p "Choice (1 or 2): " choice

echo ""

if [ "$choice" = "1" ]; then
    echo "🚀 Launching Claude Code with Resume Tailor AI plugin..."
    echo ""
    echo "Once loaded, try these commands:"
    echo "  /help                              - See all available skills"
    echo "  /resume-tailor-ai:resume-versions  - Check version history"
    echo "  /resume-tailor-ai:tailored-resume  - Tailor your resume"
    echo ""
    echo "Press Ctrl+C to exit when done."
    echo ""
    sleep 2

    cd "$PLUGIN_DIR"
    claude --plugin-dir "$PLUGIN_DIR"
else
    echo "To launch Claude Code with this plugin manually, run:"
    echo ""
    echo -e "${YELLOW}cd $PLUGIN_DIR && claude --plugin-dir .${NC}"
    echo ""
    echo "Or from anywhere:"
    echo ""
    echo -e "${YELLOW}claude --plugin-dir $PLUGIN_DIR${NC}"
    echo ""
fi

echo ""
echo "📖 For detailed testing instructions, see: TEST-PLUGIN.md"
echo "📚 For usage documentation, see: README.md"
echo ""
