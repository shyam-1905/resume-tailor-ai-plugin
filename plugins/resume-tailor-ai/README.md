# Resume Tailor AI Plugin

**AI-Powered Resume Tailoring System** for Cowork and Claude Code

Automatically tailor resumes to job descriptions using multi-agent AI processing, ATS optimization, and automated document generation with Google Drive integration.

---

## 🚀 Features

### Core Capabilities
- ✅ **Multi-Agent Tailoring** - Parallel AI agents optimize each resume section independently
- ✅ **ATS Optimization** - Comprehensive Applicant Tracking System compatibility scoring
- ✅ **Quality Review** - Internal review cycles with feedback loops for continuous improvement
- ✅ **Document Generation** - Professional DOCX and PDF creation via n8n workflow
- ✅ **Google Drive Integration** - Automatic upload and shareable link generation
- ✅ **Cover Letter Generation** - Tailored cover letters matching your resume
- ✅ **Version History** - Track and compare all resume iterations
- ✅ **Full Pipeline Automation** - End-to-end processing in one command

### 7 User-Facing Skills

| Command | Purpose | Output |
|---------|---------|--------|
| `/tailored-resume` | Multi-agent tailoring | Tailored Resume JSON |
| `/review-resume` | ATS scoring & feedback | Review report + score (0-100) |
| `/generate-document` | Create professional docs | Google Drive links (DOCX + PDF) |
| `/full-pipeline` | Complete automation | Final documents + summary |
| `/cover-letter` | Generate cover letter | Tailored cover letter doc |
| `/ats-score` | Quick ATS check | Score + recommendations |
| `/resume-versions` | Version management | List of all saved versions |

---

## 📦 Installation

### Prerequisites
- **Cowork** or **Claude Code** installed
- **n8n** workflow configured (for document generation)
- **Google Drive API** access configured in n8n

### Install Plugin

```bash
# Clone or copy the plugin to your plugins directory
cp -r resume-tailor-ai-plugin ~/.claude/plugins/

# Or install via .skill file (if packaged)
claude plugin install resume-tailor-ai.skill
```

### Configure n8n MCP

Edit `mcp-servers/n8n-config.json` with your n8n endpoint and credentials.

Your n8n workflow should:
1. Accept resume JSON in request body
2. Generate DOCX and PDF documents
3. Upload to Google Drive
4. Return Google Drive URLs in response

---

## 🎯 Quick Start

### First Time Setup

1. **Create your base resume** (one-time):
   ```
   /tailored-resume
   ```
   If no base resume exists, you'll be guided through creating one.

2. **Tailor to a job** (paste job description):
   ```
   /tailored-resume

   [Paste job description here]
   ```

3. **Review and get ATS score**:
   ```
   /review-resume
   ```

4. **Generate documents**:
   ```
   /generate-document
   ```

### Full Automated Pipeline

For complete end-to-end automation:

```
/full-pipeline

[Paste job description here]
```

This will:
- Tailor your resume
- Review and improve (with feedback loops)
- Generate DOCX and PDF documents
- Upload to Google Drive
- Return shareable links

---

## 💡 Usage Examples

### Example 1: Step-by-Step Tailoring

```bash
# Step 1: Tailor resume
/tailored-resume

Job Title: Senior Backend Engineer
Company: TechCorp
Requirements: Python, AWS, microservices, 5+ years...
[Full job description]

# Output: Tailored resume JSON saved to data/versions/v_2026-02-07_143022.json

# Step 2: Review
/review-resume

# Output: ATS Score: 87/100
# - Structure: 95/100 ✅
# - Keywords: 82/100 ⚠️ (Add "Docker", "Kubernetes")
# - Achievements: 85/100 (More quantification needed)

# Step 3: Generate documents
/generate-document

# Output:
# ✅ DOCX: https://drive.google.com/file/d/ABC123...
# ✅ PDF: https://drive.google.com/file/d/XYZ789...
```

### Example 2: Full Automation

```bash
/full-pipeline

[Paste entire job description]

# Automatically:
# 1. Tailors resume with 4 parallel agents
# 2. Reviews and provides feedback
# 3. Improves based on feedback (1-2 iterations)
# 4. Generates DOCX and PDF
# 5. Uploads to Google Drive
# 6. Returns links

# Total time: 2-5 minutes
```

### Example 3: Generate Cover Letter

```bash
/cover-letter

[Paste job description]

# Optional: Specify emphasis
Emphasis: Leadership and team building

# Output: Tailored 3-4 paragraph cover letter
# Saved to data/versions/cover-letter_2026-02-07_143022.txt
```

### Example 4: Quick ATS Check

```bash
/ats-score

# Output (in under 30 seconds):
# ATS Score: 82/100
#
# Top Recommendations:
# 1. Add "Docker" keyword (mentioned 3x in job description)
# 2. Quantify achievement in work experience #2
# 3. Move "Python" skill to top of technical skills
```

### Example 5: Version Management

```bash
/resume-versions

# Output:
# Found 12 saved resume versions:
#
# 1. v_2026-02-07_143022.json
#    Tailored for: Senior Backend Engineer at TechCorp
#    ATS Score: 87/100
#    Date: 2026-02-07 14:30:22
#
# 2. v_2026-02-05_092341.json
#    Tailored for: Full Stack Developer at StartupXYZ
#    ATS Score: 91/100
#    Date: 2026-02-05 09:23:41
#
# [Compare] [View] [Delete] [Restore]
```

---

## 🏗️ Architecture

### Multi-Agent System

The plugin uses parallel AI agents for optimal performance:

```
Job Description
    ↓
Parse & Analyze
    ↓
┌───────────────┼───────────────┐
↓               ↓               ↓
Work Experience  Skills      Profile Summary
Agent           Agent         Agent
↓               ↓               ↓
Tailored        Tailored       Tailored
└───────────────┼───────────────┘
    ↓
Combine Sections
    ↓
Review Agent (Quality Check)
    ↓
Feedback Loop (if needed)
    ↓
Final Tailored Resume JSON
    ↓
n8n MCP (Document Generation)
    ↓
Google Drive Links
```

### Internal Sub-Agents

- **work-experience-agent**: STAR method achievements, quantification
- **skills-agent**: ATS keyword optimization, prioritization
- **profile-summary-agent**: Compelling 2-4 sentence summaries
- **projects-agent**: Project relevance and impact highlighting
- **review-agent-core**: 5-component ATS scoring + recommendations

---

## 📊 Resume JSON Schema

The plugin uses a comprehensive ATS-optimized JSON schema:

```json
{
  "personal_info": {
    "full_name": "string",
    "email": "string",
    "phone": "string",
    "location": {...},
    "linkedin": "url",
    "github": "url"
  },
  "profile_summary": "string (2-4 sentences)",
  "work_experience": [
    {
      "company": "string",
      "position": "string",
      "start_date": "YYYY-MM",
      "end_date": "YYYY-MM|Present",
      "achievements": ["..."],
      "technologies": ["..."]
    }
  ],
  "skills": {
    "technical": ["..."],
    "soft_skills": ["..."],
    "certifications": [...],
    "languages": [...]
  },
  "education": [...],
  "projects": [...],
  "metadata": {
    "version": "string",
    "tailored_for": "string",
    "ats_keywords": [...]
  }
}
```

Full schema: `data/resume-schema.json`

---

## 🔧 Configuration

### Plugin Settings

Edit `.claude-plugin/plugin.json` to customize:

```json
{
  "configuration": {
    "base_resume_location": "data/base-resume.json",
    "versions_directory": "data/versions/",
    "auto_save_versions": true,
    "default_output_format": "both",  // "docx", "pdf", or "both"
    "ats_threshold": 75  // Minimum acceptable ATS score
  }
}
```

### n8n Workflow Requirements

Your n8n workflow should expose an HTTP endpoint that:

**Request:**
```json
{
  "headers": {},
  "query": {},
  "body": {
    // Full resume JSON here
  }
}
```

**Response:**
```json
{
  "docx_url": "https://drive.google.com/...",
  "pdf_url": "https://drive.google.com/...",
  "file_id": "ABC123..."
}
```

---

## 📝 Best Practices

### 1. Maintain an Honest Base Resume

Your base resume should contain:
- ALL your work experience (even if some is less relevant)
- ALL skills you genuinely have
- ALL education and certifications
- Quantified achievements with real numbers

The tailoring process will prioritize and reframe—not fabricate.

### 2. Update Your Base Resume Regularly

```bash
# Edit your base resume
nano data/base-resume.json

# Or update from a new version you created
/resume-versions
# Select "Set as new base resume"
```

### 3. Review Before Sending

Even with AI tailoring:
- Read the final resume carefully
- Ensure all facts are accurate
- Verify phone numbers and emails
- Check for any awkward phrasing

### 4. Keep Version History

The plugin auto-saves every tailored version. Benefits:
- Track what worked for different jobs
- A/B test different approaches
- Reuse successful tailoring for similar roles

### 5. Iterate on Feedback

If ATS score is below 80:
```bash
/review-resume
# Read recommendations

# Edit the JSON manually or re-tailor
/tailored-resume [same job, with adjustments]

/review-resume
# Check if score improved
```

---

## 🎓 Understanding ATS Scores

### Score Breakdown (0-100)

| Component | Weight | What It Measures |
|-----------|--------|------------------|
| Structure | 20% | Proper sections, logical flow |
| Formatting | 20% | Consistent formatting, readability |
| Keywords | 25% | Job-relevant keywords, density |
| Content Quality | 25% | Achievement quantification, clarity |
| Scanability | 10% | Easy for ATS parsers to read |

### Score Interpretation

- **90-100**: Excellent - Submit with confidence
- **80-89**: Good - Minor tweaks recommended
- **70-79**: Fair - Needs improvement
- **Below 70**: Weak - Significant revision needed

---

## 🐛 Troubleshooting

### "Base resume not found"

**Solution**: Create your base resume:
1. Use `/tailored-resume` and follow prompts
2. Or manually create `data/base-resume.json` following schema

### "n8n MCP connection failed"

**Solution**: Check MCP configuration:
1. Verify endpoint URL in `mcp-servers/n8n-config.json`
2. Test n8n webhook manually with `curl`
3. Check authorization Bearer token is valid

### "ATS score unexpectedly low"

**Common causes**:
- Missing required keywords from job description
- No quantified achievements
- Inconsistent formatting
- Vague bullet points without action verbs

**Solution**: Run `/review-resume` for detailed recommendations

### "Subagent timeout"

**Solution**: Reduce resume size or simplify:
1. Remove less relevant work experience
2. Consolidate older roles (>10 years ago)
3. Limit projects to 3-5 most impressive

---

## 🤝 Contributing

Want to improve the plugin?

1. Report issues or suggestions
2. Add new internal agents (e.g., education-agent)
3. Enhance ATS scoring algorithms
4. Add resume templates
5. Improve cover letter generation

---

## 📄 License

MIT License - Feel free to use, modify, and distribute.

---

## 🙏 Credits

**Created by**: shyam (@shyam190501@gmail.com)
**Version**: 1.0.0
**Last Updated**: February 7, 2026

**Built with**:
- Claude Sonnet 4.5 (Anthropic)
- Cowork Mode
- Claude Agent SDK
- n8n workflow automation
- Google Drive API

---

## 📚 Additional Resources

- **Resume JSON Schema**: `data/resume-schema.json`
- **n8n Configuration**: `mcp-servers/n8n-config.json`
- **Skill Documentation**: `skills/*/SKILL.md`
- **Interview Notes**: `../plugin-interview.md`

---

**Need Help?** Review the skill documentation in `skills/*/SKILL.md` for detailed usage instructions.

**Pro Tip**: Start with `/full-pipeline` for the fastest results, then use individual skills for fine-tuning!
