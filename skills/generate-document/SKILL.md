---
name: generate-document
description: Converts resume JSON to formatted DOCX and PDF documents via n8n MCP. Uploads documents to Google Drive and returns shareable links for download. Use this skill to generate final submission-ready resume documents with professional formatting.
---

# Document Generation Skill

This skill converts resume JSON into professionally formatted DOCX and PDF documents and uploads them to Google Drive.

## Overview

When a user needs formatted documents, this skill:
1. Loads the target resume JSON (tailored or base)
2. Calls the n8n MCP workflow to generate DOCX and PDF
3. Uploads documents to configured Google Drive folder
4. Returns shareable download links
5. Provides guidance on document usage

## Prerequisites

Before starting, you need:
- **Resume JSON**: Tailored version or base resume
- **N8N Workflow Access**: Configured at `mcp-servers/n8n-config.json`
- **Google Drive Access**: For document uploads (if configured)

If prerequisites missing, guide user to set them up or use alternative workflow.

## Workflow

### Step 1: Select Resume to Convert

```python
# Determine which resume to convert
resume_selection = {
    "recent_tailored": check_for_recent_version(),
    "base_resume": check_if_exists("../../../data/base-resume.json"),
    "user_specified": None
}

# Get resume JSON
if user_specified_version:
    resume_path = f"../../../data/versions/{version_id}.json"
    resume_json = Read(resume_path)
elif recent_tailored_exists:
    resume_files = list_files("../../../data/versions/")
    latest = sort_by_timestamp(resume_files)[-1]
    resume_json = Read(latest)
else:
    # Ask user
    prompt = AskUserQuestion({
        "question": "Which resume should I convert to documents?",
        "options": [
            "My latest tailored version",
            "My base resume",
            "I'll specify a version ID"
        ]
    })

# Verify resume is valid
validate_resume_json(resume_json)
```

### Step 2: Ask for Document Preferences (Optional)

```python
# Optional: Get user preferences for document generation
preferences = AskUserQuestion({
    "question": "Document generation preferences:",
    "options": [
        {
            "label": "Generate both DOCX and PDF",
            "description": "Create both formats (recommended)"
        },
        {
            "label": "DOCX only",
            "description": "Microsoft Word format only"
        },
        {
            "label": "PDF only",
            "description": "Portable PDF format only"
        }
    ]
})

# Optional: Get filename preferences
filename_prompt = AskUserQuestion({
    "question": "Document naming:",
    "options": [
        {
            "label": "Auto-generate filename",
            "description": "Based on job title and date"
        },
        {
            "label": "Custom filename",
            "description": "I'll specify the name"
        }
    ]
})

if custom_filename:
    custom_name = get_user_input("Enter desired filename (without extension)")
else:
    # Generate from resume
    job_title = resume_json.get("metadata", {}).get("tailored_for", "Resume")
    date_stamp = get_timestamp()
    custom_name = f"Resume-{job_title}-{date_stamp}"
```

### Step 3: Call N8N Workflow via MCP

```python
# Build n8n request payload
n8n_payload = {
    "resume_json": resume_json,
    "filename": custom_name,
    "formats": preferences.get("formats", ["docx", "pdf"]),
    "upload_to_drive": preferences.get("upload_to_drive", True)
}

# Call n8n MCP endpoint
n8n_response = MCP_call(
    mcp_server="n8n-mcp",
    endpoint="resume_to_document",
    method="POST",
    payload=n8n_payload
)

# Parse response
if n8n_response.status == "success":
    document_urls = {
        "docx_url": n8n_response.docx_url,
        "pdf_url": n8n_response.pdf_url,
        "folder_url": n8n_response.drive_folder_url,
        "file_ids": n8n_response.file_ids
    }
else:
    # Handle error
    handle_n8n_error(n8n_response)
```

### Step 4: Generate Summary and Provide Links

```python
# Build user-facing response
summary = f"""
✅ **Documents Generated Successfully!**

📄 Generated Documents:
{f'- DOCX: {document_urls.docx_url}' if document_urls.docx_url else ''}
{f'- PDF: {document_urls.pdf_url}' if document_urls.pdf_url else ''}

📁 Google Drive Folder: {document_urls.folder_url}

📋 Document Details:
- Filename: {custom_name}
- Generated: {get_current_timestamp()}
- Based on: {get_resume_source(resume_json)}

💡 **Next Steps:**
1. Download the PDF or DOCX from the links above
2. Preview to ensure formatting looks correct
3. Make any manual edits if needed
4. Submit to job applications or share with recruiters

🔗 **Quick Tips:**
- PDF is best for online applications (preserves formatting)
- DOCX is best if you need to make last-minute edits
- Both are ATS-friendly formats
- Keep a copy in your records for future use

Need anything else?
- `/review-resume` - Get quality feedback before submitting
- `/cover-letter` - Generate a matching cover letter
- `/tailor-resume` - Tailor for another job and regenerate documents
"""

return summary
```

### Step 5: Offer Follow-Up Actions

```python
follow_up = AskUserQuestion({
    "question": "What would you like to do next?",
    "options": [
        {
            "label": "Generate cover letter",
            "description": "Create a matching cover letter to accompany this resume"
        },
        {
            "label": "Review the documents",
            "description": "Get quality feedback on the generated resume"
        },
        {
            "label": "Tailor for another job",
            "description": "Create a new version targeted at a different role"
        },
        {
            "label": "Done for now",
            "description": "I'm ready to submit or apply"
        }
    ]
})

# Route to appropriate skill
if follow_up == "cover_letter":
    trigger_skill("cover-letter")
elif follow_up == "review":
    trigger_skill("review-resume")
elif follow_up == "tailor":
    trigger_skill("tailored-resume")
```

## Input/Output

### Input (from user conversation)

```
User: "Generate DOCX and PDF for my resume"
OR
User: "Create documents from my tailored version"
OR
User: "I need a PDF to submit to the company"
```

### Output (document links)

```
✅ Documents Generated Successfully!

DOCX: [Download Link]
PDF: [Download Link]

Google Drive Folder: [Folder Link]

Filename: Resume-Senior-Engineer-2026-02-08.docx
Generated: Feb 8, 2026 at 2:30 PM
Based on: Tailored for Senior Backend Engineer
```

## Examples

### Example 1: Generate from Latest Tailored Resume

```
User: "Create PDF of my latest tailored resume"

→ System detects most recent tailored version
→ Calls n8n to generate PDF
→ Uploads to Google Drive
→ PDF Link: https://drive.google.com/file/d/...
→ Ready for submission
```

### Example 2: Generate Both Formats with Custom Name

```
User: "Generate DOCX and PDF. Call it 'John_Smith_Resume.docx'"

→ System uses base or latest resume
→ Creates both DOCX and PDF
→ Names both with custom filename
→ Returns both download links
→ Suggests cover letter generation
```

### Example 3: Batch Generate Multiple Versions

```
User: "Generate documents from all my tailored versions"

→ System lists all versions in data/versions/
→ Generates DOCX and PDF for each
→ Organizes in Google Drive by version date
→ Returns summary with all links
```

## Technical Details

### N8N Workflow Integration

The n8n workflow handles:
1. **DOCX Generation**: Uses Python-docx to create formatted Word document
2. **PDF Generation**: Converts DOCX to PDF (via LibreOffice or similar)
3. **Formatting**: Applies professional styling, fonts, spacing
4. **Google Drive Upload**: Authenticates with Google API and uploads both files
5. **Link Generation**: Returns shareable Google Drive links

### Resume JSON → Document Conversion

**Resume sections mapped to document:**
- `personal_info.name` → Document header
- `personal_info.email`, `phone`, `location` → Contact info
- `profile_summary` → Professional summary paragraph
- `work_experience` → Formatted work history
- `skills` → Skills section with grouping
- `education` → Education section
- `projects` → Projects section (if present)
- `certifications` → Certifications (if present)
- `awards` → Awards (if present)

**Formatting applied:**
- Professional fonts (Calibri, Arial)
- Proper spacing and margins
- Bold section headers
- Bullet points for achievements
- Proper date formatting

### Google Drive Integration

Configuration in `mcp-servers/n8n-config.json`:
```json
{
  "upload_to_drive": true,
  "drive_folder": "Resume Submissions",
  "share_permissions": "link-shareable"
}
```

## Quality Checklist

Before returning success, verify:
- [ ] Resume JSON is valid and complete
- [ ] N8N workflow executed successfully
- [ ] Both DOCX and PDF generated (if requested)
- [ ] Google Drive upload successful
- [ ] Shareable links returned
- [ ] Document preserves all resume content
- [ ] Formatting is professional and scannable
- [ ] ATS compatibility maintained

## Error Handling

### N8N Workflow Failure

```python
if n8n_response.status == "error":
    if n8n_response.error_code == "resume_invalid":
        return "Resume JSON is incomplete. Please review and fix these fields: ..."

    elif n8n_response.error_code == "google_auth_failed":
        return "Google Drive authentication failed. Please reconnect your Google account."

    elif n8n_response.error_code == "generation_timeout":
        return "Document generation took too long. Please try again or contact support."

    else:
        return f"Document generation failed: {n8n_response.error_message}"
```

### Invalid Resume JSON

```python
validation_errors = validate_resume_schema(resume_json)
if validation_errors:
    error_summary = f"""
    Resume has validation errors:
    {format_validation_errors(validation_errors)}

    Please fix these before generating documents.
    Use `/review-resume` to identify issues.
    """
    return error_summary
```

### Google Drive Not Accessible

```python
if google_drive_error:
    return """
    ⚠️ Google Drive upload failed. Documents generated locally.

    Options:
    1. Connect your Google Drive account (via settings)
    2. Download documents manually and upload to Drive yourself
    3. Continue with other resume tools

    Your documents are still available for download.
    """
```

## Tips for Great Documents

1. **Download immediately after generation** - Links expire after 24 hours
2. **Test with ATS scanners** - Use online ATS review tools to verify formatting
3. **Keep both DOCX and PDF** - Different companies prefer different formats
4. **Don't manually edit formatted documents** - Regenerate if changes needed
5. **Review the PDF in your application system** - See how it renders to recruiters

## File Management

### Naming Convention

Generated files follow pattern:
```
{job_title}-{version_date}.docx
{job_title}-{version_date}.pdf
```

Example:
```
Senior-Backend-Engineer-2026-02-08.docx
Senior-Backend-Engineer-2026-02-08.pdf
```

### Google Drive Organization

Structure in Drive:
```
Resume Submissions/
├── By Role/
│   ├── Senior Backend Engineer/
│   │   ├── Senior-Backend-Engineer-2026-02-08.docx
│   │   └── Senior-Backend-Engineer-2026-02-08.pdf
│   └── Product Manager/
└── By Date/
    ├── 2026-02-08/
    └── 2026-02-07/
```

## References

- N8N configuration: `../../mcp-servers/n8n-config.json`
- Resume schema: `../../../data/resume-schema.json`
- Tailored resume: `../tailored-resume/SKILL.md`
- Review resume: `../review-resume/SKILL.md`
- Cover letter: `../cover-letter/SKILL.md`

---

**Remember**: Documents are your first impression. Ensure they're professional, error-free, and optimized for both human recruiters and ATS systems.
