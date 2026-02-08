# Resume Tailor AI Marketplace

A Claude Code marketplace containing AI-powered resume tailoring plugins.

## Installation

Add this marketplace to Claude Code:

```bash
claude plugin marketplace add https://github.com/shyam-1905/resume-tailor-ai-plugin.git
```

Then install the plugin:

```bash
claude plugin install resume-tailor-ai@resume-tailor-ai-marketplace
```

Enable the plugin:

```bash
claude plugin enable resume-tailor-ai
```

Restart Claude Code to activate the plugin.

## Plugins Included

### resume-tailor-ai

AI-powered resume tailoring system with:
- Multi-agent tailoring for work experience, skills, and profile summary
- ATS optimization and scoring
- Automated document generation (DOCX/PDF)
- Google Drive integration
- Cover letter generation
- Version history tracking

**Skills:**
- `/tailored-resume` - Multi-agent resume tailoring
- `/review-resume` - ATS scoring & feedback
- `/generate-document` - Create professional documents
- `/full-pipeline` - Complete automation
- `/cover-letter` - Generate cover letter
- `/ats-score` - Quick ATS check
- `/resume-versions` - Version management

For detailed plugin documentation, see [plugins/resume-tailor-ai/README.md](plugins/resume-tailor-ai/README.md).

## Requirements

- Claude Code 2.1.0 or higher
- n8n workflow server (for document generation)
- Google Drive API access (configured in n8n)

## License

MIT
