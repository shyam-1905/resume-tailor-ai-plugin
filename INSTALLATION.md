# Installation Guide - Resume Tailor AI Plugin

Complete step-by-step installation instructions for the Resume Tailor AI plugin.

---

## Prerequisites

Before installing, ensure you have:

1. **Cowork** or **Claude Code** installed and working
2. **n8n** instance running (for document generation)
3. **Google Drive API** configured in n8n
4. Basic familiarity with JSON files

---

## Installation Steps

### Step 1: Install the Plugin

#### Option A: From Source Directory

```bash
# Navigate to your plugins directory
cd ~/.claude/plugins/

# Copy the plugin
cp -r /path/to/resume-tailor-ai-plugin ./

# Verify installation
ls ~/.claude/plugins/resume-tailor-ai-plugin/
```

#### Option B: From .skill Package (if available)

```bash
# Install using Claude Code
claude plugin install resume-tailor-ai.skill

# Or using Cowork
# The plugin will be available in your plugins list
```

### Step 2: Configure n8n Integration

1. **Open the n8n config file:**
   ```bash
   nano ~/.claude/plugins/resume-tailor-ai-plugin/mcp-servers/n8n-config.json
   ```

2. **Update the configuration** with your n8n details:
   ```json
   {
     "mcpServers": {
       "n8n-mcp": {
         "command": "npx",
         "args": [
           "-y",
           "supergateway",
           "--streamableHttp",
           "YOUR_N8N_WEBHOOK_URL",
           "--header",
           "authorization:Bearer YOUR_AUTH_TOKEN"
         ]
       }
     }
   }
   ```

3. **Replace placeholders:**
   - `YOUR_N8N_WEBHOOK_URL`: Your n8n webhook endpoint
   - `YOUR_AUTH_TOKEN`: Your n8n authentication token

### Step 3: Set Up n8n Workflow

Your n8n workflow should include these nodes:

#### 1. Webhook Trigger Node
- **Method**: POST
- **Path**: `/mcp-server/http` (or your custom path)
- **Authentication**: Bearer Token

#### 2. Function Node - Parse Resume JSON
```javascript
// Extract resume data from request body
const resumeData = items[0].json.body;

return [{
  json: {
    resume: resumeData,
    timestamp: new Date().toISOString()
  }
}];
```

#### 3. Google Docs Node - Create DOCX
- **Operation**: Create Document
- **Title**: `Resume_{{$json.resume.personal_info.full_name}}_{{$json.timestamp}}`
- **Body**: Format the resume data into document structure

#### 4. Google Drive Node - Convert to PDF
- **Operation**: Convert Document
- **Format**: PDF

#### 5. Google Drive Node - Upload Files
- **Operation**: Upload
- **Folder**: Your resumes folder ID

#### 6. Function Node - Format Response
```javascript
return [{
  json: {
    docx_url: $node["Google Docs"].json.url,
    pdf_url: $node["PDF Converter"].json.url,
    file_id: $node["Upload"].json.id,
    success: true
  }
}];
```

#### 7. Respond to Webhook Node
- Return the formatted response

### Step 4: Test n8n Integration

Test your n8n workflow:

```bash
# Test with curl
curl -X POST https://your-n8n-url.com/mcp-server/http \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "headers": {},
    "query": {},
    "body": {
      "personal_info": {
        "full_name": "Test User"
      },
      "profile_summary": "Test summary",
      "work_experience": []
    }
  }'
```

Expected response:
```json
{
  "docx_url": "https://drive.google.com/...",
  "pdf_url": "https://drive.google.com/...",
  "file_id": "abc123"
}
```

### Step 5: Create Your Base Resume

1. **Copy the template:**
   ```bash
   cd ~/.claude/plugins/resume-tailor-ai-plugin/data/
   cp base-resume-template.json base-resume.json
   ```

2. **Edit your base resume:**
   ```bash
   nano base-resume.json
   ```

3. **Fill in your information:**
   - Personal info (name, email, phone, location)
   - Profile summary
   - Work experience (all of it, even less relevant roles)
   - Skills (technical and soft skills)
   - Education
   - Projects, certifications, awards, volunteer work

4. **Validate the JSON:**
   ```bash
   # Check if JSON is valid
   python3 -m json.tool base-resume.json > /dev/null && echo "✅ Valid JSON" || echo "❌ Invalid JSON"
   ```

### Step 6: Test the Plugin

#### Test 1: Check Plugin Loading
```bash
# In Cowork or Claude Code
/help

# Look for resume-tailor-ai skills in the output
```

#### Test 2: Quick ATS Score
```
/ats-score

# Should load your base resume and provide a score
# This tests file reading and basic functionality
```

#### Test 3: Tailor Resume
```
/tailored-resume

Job Title: Software Engineer
Requirements: Python, AWS, 3+ years experience
[Full job description]

# Should create a tailored version in data/versions/
```

#### Test 4: Generate Document
```
/generate-document

# Should call n8n and return Google Drive links
# This tests MCP integration
```

#### Test 5: Full Pipeline
```
/full-pipeline

[Paste job description]

# Should complete full workflow and return documents
```

---

## Troubleshooting Installation

### Issue: Plugin Not Found

**Symptoms:** `/tailored-resume` not recognized

**Solution:**
```bash
# Check plugin directory
ls ~/.claude/plugins/

# Ensure resume-tailor-ai-plugin exists

# Check plugin.json exists in correct location
ls ~/.claude/plugins/resume-tailor-ai-plugin/.claude-plugin/plugin.json

# Restart Cowork/Claude Code
```

### Issue: Base Resume Not Found

**Symptoms:** "Error: Base resume not found at data/base-resume.json"

**Solution:**
```bash
# Create base resume from template
cd ~/.claude/plugins/resume-tailor-ai-plugin/data/
cp base-resume-template.json base-resume.json
nano base-resume.json  # Edit with your info
```

### Issue: n8n Connection Failed

**Symptoms:** "Error: Failed to connect to n8n MCP"

**Solution:**
1. Test n8n endpoint directly with curl (see Step 4)
2. Check authorization token is correct
3. Verify n8n workflow is activated
4. Check network/firewall settings
5. Review n8n logs for errors

### Issue: Invalid JSON in Base Resume

**Symptoms:** "JSON parse error" or "Unexpected token"

**Solution:**
```bash
# Validate JSON syntax
python3 -m json.tool base-resume.json

# Common errors:
# - Missing comma between fields
# - Extra comma after last field
# - Unescaped quotes in strings
# - Missing closing brackets/braces
```

### Issue: Skills Not Triggering

**Symptoms:** Skills don't run when expected

**Solution:**
1. Use exact slash command: `/tailored-resume`
2. Check skill descriptions match your intent
3. Review trigger phrases in plugin.json
4. Restart Cowork/Claude Code

### Issue: Google Drive Upload Fails

**Symptoms:** n8n returns error about Google Drive

**Solution:**
1. Check Google Drive API credentials in n8n
2. Verify OAuth2 token hasn't expired
3. Ensure destination folder ID is correct
4. Check Google Drive storage quota
5. Review Google Drive API permissions

---

## Post-Installation Configuration

### Optional: Customize Plugin Settings

Edit `~/.claude/plugins/resume-tailor-ai-plugin/.claude-plugin/plugin.json`:

```json
{
  "configuration": {
    "base_resume_location": "data/base-resume.json",
    "versions_directory": "data/versions/",
    "auto_save_versions": true,
    "default_output_format": "both",
    "ats_threshold": 75
  }
}
```

**Settings explained:**
- `base_resume_location`: Path to your master resume JSON
- `versions_directory`: Where tailored versions are saved
- `auto_save_versions`: Automatically save every tailored version
- `default_output_format`: "docx", "pdf", or "both"
- `ats_threshold`: Minimum acceptable ATS score (triggers warnings)

### Optional: Set Up Resume Templates

Create custom resume templates in `data/templates/`:

```bash
mkdir -p ~/.claude/plugins/resume-tailor-ai-plugin/data/templates/

# Add template files (future feature)
# - modern-template.json
# - ats-optimized-template.json
# - creative-template.json
```

### Optional: Enable Advanced Features

For power users, enable advanced settings in your Cowork/Claude Code config:

```json
{
  "plugins": {
    "resume-tailor-ai": {
      "parallel_agents": true,
      "max_review_iterations": 3,
      "auto_improve_threshold": 80,
      "verbose_logging": false
    }
  }
}
```

---

## Verification Checklist

After installation, verify:

- [ ] Plugin directory exists at `~/.claude/plugins/resume-tailor-ai-plugin/`
- [ ] `.claude-plugin/plugin.json` file is present and valid
- [ ] n8n MCP configuration is updated with your credentials
- [ ] n8n workflow is created and tested
- [ ] base-resume.json exists and contains your information
- [ ] data/versions/ directory exists
- [ ] `/ats-score` command works and returns a score
- [ ] `/tailored-resume` creates a new version file
- [ ] `/generate-document` calls n8n and returns Google Drive links
- [ ] All 7 skills are recognized by Cowork/Claude Code

---

## Updating the Plugin

To update to a new version:

```bash
# Backup your data
cp -r ~/.claude/plugins/resume-tailor-ai-plugin/data ~/resume-backup

# Remove old version
rm -rf ~/.claude/plugins/resume-tailor-ai-plugin

# Install new version (same as Step 1)
cp -r /path/to/new-version ~/.claude/plugins/

# Restore your data
cp -r ~/resume-backup/* ~/.claude/plugins/resume-tailor-ai-plugin/data/

# Restart Cowork/Claude Code
```

---

## Getting Help

**Issue not resolved?**

1. Check the README.md for usage examples
2. Review skill documentation in `skills/*/SKILL.md`
3. Check n8n workflow logs
4. Review the interview notes in `plugin-interview.md`
5. Contact: shyam190501@gmail.com

---

## Next Steps

Once installed:

1. Read the [README.md](README.md) for usage examples
2. Review the [Quick Start Guide](#quick-start) in README
3. Try `/ats-score` to test your base resume
4. Tailor your first resume with `/tailored-resume`
5. Automate everything with `/full-pipeline`

**Happy job hunting! 🚀**
