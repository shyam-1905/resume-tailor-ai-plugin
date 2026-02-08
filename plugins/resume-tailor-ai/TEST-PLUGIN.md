# Testing Resume Tailor AI Plugin

## Quick Test Guide

### 1. Load the Plugin

```bash
cd /Users/shyamyenna/create-plugin
claude --plugin-dir ./resume-tailor-ai-plugin
```

### 2. Verify Plugin Loaded

Once Claude Code starts, run:
```
/help
```

You should see skills listed under the namespace `resume-tailor-ai:` (or just the skill names if they're recognized)

### 3. List Available Skills

Expected skills:
- `/resume-tailor-ai:tailored-resume` - Multi-agent resume tailoring
- `/resume-tailor-ai:review-resume` - Review and ATS scoring
- `/resume-tailor-ai:generate-document` - Generate DOCX/PDF documents
- `/resume-tailor-ai:full-pipeline` - Complete automation
- `/resume-tailor-ai:cover-letter` - Generate cover letters
- `/resume-tailor-ai:ats-score` - Quick ATS analysis
- `/resume-tailor-ai:resume-versions` - Version management

### 4. Test Individual Skills

#### Test 1: Check if base resume exists
```
/resume-tailor-ai:resume-versions
```
This should list existing resume versions or tell you no versions exist yet.

#### Test 2: Create a test tailored resume
```
/resume-tailor-ai:tailored-resume

Job Title: Senior Software Engineer
Company: Test Company
Requirements: Python, AWS, Docker, Kubernetes, 5+ years experience
Responsibilities:
- Build scalable backend systems
- Lead technical architecture decisions
- Mentor junior developers
```

This will:
- Check for base resume (create one if missing)
- Parse the job description
- Spawn parallel agents to tailor sections
- Save the tailored version

#### Test 3: Review the tailored resume
```
/resume-tailor-ai:review-resume
```

This should analyze the resume and provide an ATS score.

#### Test 4: Generate documents (requires n8n)
```
/resume-tailor-ai:generate-document
```

This will call your n8n workflow to create DOCX and PDF files.

### 5. Test MCP Server Connection

The plugin uses the n8n MCP server for document generation. To verify it's working:

1. Check MCP server is loaded:
```
/help
```
Look for n8n-related tools in the available tools list.

2. Test n8n connection manually:
```bash
curl -X POST https://n8n.yennashyamprasadreddy.com/mcp-server/http \
  -H "authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJjNzk2ZDFhNy00OTAwLTQxZjQtYTcwZC00OGI5NzQ1NDY5YmUiLCJpc3MiOiJuOG4iLCJhdWQiOiJtY3Atc2VydmVyLWFwaSIsImp0aSI6ImZlMjA5Nzk5LWNkODEtNGExOS05NzgyLWE3OTAwY2IzNWY0ZiIsImlhdCI6MTc3MDUxNjY4OH0.HqutAtTMcYji_pgfOeu2bQ0w39-QeAEzP-PNYdeZqfI" \
  -H "Content-Type: application/json" \
  -d '{"test": "data"}'
```

## Expected File Structure After Testing

```
resume-tailor-ai-plugin/
├── .claude-plugin/
│   └── plugin.json              ✅ Plugin manifest (simplified)
├── .mcp.json                    ✅ MCP server config (moved to root)
├── skills/
│   ├── tailored-resume/
│   │   └── SKILL.md             ✅ Main tailoring skill
│   ├── review-resume/
│   │   └── SKILL.md             ✅ Review & scoring skill
│   ├── generate-document/
│   │   └── SKILL.md             ✅ Document generation skill
│   ├── full-pipeline/
│   │   └── SKILL.md             ✅ End-to-end automation
│   ├── cover-letter/
│   │   └── SKILL.md             ✅ Cover letter generation
│   ├── ats-score/
│   │   └── SKILL.md             ✅ Quick ATS check
│   ├── resume-versions/
│   │   └── SKILL.md             ✅ Version management
│   └── _internal/               ✅ Internal sub-agents
│       ├── work-experience-agent/
│       ├── skills-agent/
│       ├── profile-summary-agent/
│       ├── projects-agent/
│       └── review-agent-core/
├── data/
│   ├── resume-schema.json       ✅ JSON schema
│   ├── base-resume.json         ⏳ Created on first use
│   ├── base-resume-template.json ✅ Template
│   └── versions/                ✅ Saved versions (empty initially)
├── mcp-servers/
│   └── n8n-config.json          ⚠️  Deprecated (moved to .mcp.json)
├── README.md
├── INSTALLATION.md
└── TEST-PLUGIN.md               ✅ This file

## Troubleshooting

### Issue: Skills not showing up

**Solution**: Check that each skill directory has a `SKILL.md` file with proper frontmatter:
```markdown
---
name: skill-name
description: What this skill does
---
```

### Issue: MCP server not loading

**Solution**:
1. Verify `.mcp.json` exists at plugin root
2. Check n8n endpoint is accessible
3. Verify Bearer token is valid

### Issue: "Base resume not found"

**Solution**: This is expected on first run. The skill will guide you to create one.

### Issue: Agent spawning fails

**Solution**:
1. Ensure Task tool is available in Claude Code
2. Check that internal agent SKILL.md files are readable
3. Verify file paths in skill instructions are correct

## Performance Benchmarks

Expected performance for typical resume (10 years experience, 5 work positions):

| Operation | Expected Time | Parallel Agents |
|-----------|---------------|-----------------|
| Parse job description | 5-10s | N/A |
| Tailor work experience | 30-60s | 1 agent |
| Tailor skills | 20-40s | 1 agent |
| Tailor profile summary | 15-30s | 1 agent |
| Review & ATS scoring | 30-60s | 1 agent |
| Document generation (n8n) | 10-30s | External |
| **Total (full pipeline)** | **2-5 minutes** | **4-5 parallel** |

## Success Criteria

✅ Plugin loads without errors
✅ All 7 skills are available
✅ MCP server connection successful
✅ Can create/tailor a test resume
✅ ATS scoring works
✅ Document generation produces Google Drive links
✅ Version management tracks changes

## Next Steps After Testing

1. **Create your base resume**: Use the schema to fill in your actual experience
2. **Test with real job descriptions**: Try 2-3 different job postings
3. **Verify ATS scores**: Aim for 80+ scores
4. **Check generated documents**: Ensure formatting looks professional
5. **Share with team**: If successful, add to a marketplace

## Notes

- Internal agents in `skills/_internal/` are used by the main skills but not directly invocable
- The plugin automatically saves each tailored version with timestamps
- Google Drive links are shareable and can be sent directly to applications
- All processing happens locally except document generation (via n8n)
