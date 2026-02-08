---
name: resume-versions
description: Lists all saved resume versions from data/versions/ directory with metadata. Shows version dates, target roles, ATS scores, and modification times. Enables comparison between versions and management of multiple resume variants.
---

# Resume Versions Skill

This skill helps you manage, browse, and compare all your saved resume versions.

## Overview

When a user needs to manage resume versions, this skill:
1. Scans the `data/versions/` directory
2. Extracts metadata from each version
3. Organizes versions chronologically and by target role
4. Displays summary information for each
5. Enables comparison between versions
6. Provides quick access and management options

**Perfect for**: Tracking progress, choosing which version to use, comparing tailoring results

## Workflow

### Step 1: List All Versions

```python
# Scan versions directory
versions_dir = "../../../data/versions/"
version_files = list_files(versions_dir)  # All .json files

# Parse each version
versions = []
for file in version_files:
    version_json = Read(file)

    version_info = {
        "file_path": file,
        "version_id": extract_version_id(file),
        "created_date": extract_date(version_json.metadata.last_updated),
        "tailored_for": version_json.metadata.tailored_for,
        "target_roles": version_json.metadata.target_roles,
        "ats_keywords": version_json.metadata.ats_keywords,
        "file_size": get_file_size(file),
        "achievement_count": count_achievements(version_json),
        "skill_count": count_skills(version_json)
    }

    versions.append(version_info)

# Sort by date (newest first)
versions = sort_by_date(versions, descending=True)
```

### Step 2: Display Version List

```python
response = f"""
📚 **YOUR RESUME VERSIONS**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Total Versions: {len(versions)}
Base Resume: {check_if_exists("../../../data/base-resume.json")}

"""

if len(versions) == 0:
    response += """
No tailored versions yet. Create your first tailored resume with:
→ `/tailored-resume`
"""
else:
    response += "📋 **All Versions** (newest first):\n\n"

    for i, version in enumerate(versions, 1):
        response += f"""
{i}. {format_version_name(version)}
   Created: {format_date(version.created_date)}
   Target: {version.tailored_for or "Base resume"}
   Roles: {', '.join(version.target_roles) if version.target_roles else "General"}
   Size: {version.achievement_count} achievements, {version.skill_count} skills
   Status: Ready to use
"""

response += f"""

🔍 **QUICK ACTIONS**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
"""

follow_up = AskUserQuestion({
    "question": "What would you like to do?",
    "options": [
        "View detailed information on a version",
        "Compare two versions side-by-side",
        "Review specific version",
        "Generate documents from a version",
        "Delete old version(s)",
        "Create a new tailored version"
    ]
})

return response, follow_up
```

### Step 3: Detailed Version View

If user selects a version:

```python
selected_version = get_user_selection(versions)
version_json = Read(selected_version.file_path)

response = f"""
📄 **VERSION DETAILS**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Version ID: {selected_version.version_id}
Created: {format_date(selected_version.created_date)}
File Path: {selected_version.file_path}
File Size: {selected_version.file_size}

📍 **TARGET INFORMATION**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Tailored For: {version_json.metadata.tailored_for}
Target Roles: {', '.join(version_json.metadata.target_roles)}

🔑 **ATS KEYWORDS** ({len(version_json.metadata.ats_keywords)})
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
{format_keywords(version_json.metadata.ats_keywords)}

📊 **CONTENT SUMMARY**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Work Experience: {len(version_json.work_experience)} roles
Skills: {len(version_json.skills.technical)} technical, {len(version_json.skills.soft_skills)} soft skills
Projects: {len(version_json.projects or [])}
Education: {len(version_json.education)}
Achievements: {count_achievements(version_json)} total bullets quantified

🎯 **QUICK ACTIONS**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
"""

action = AskUserQuestion({
    "question": "What do you want to do with this version?",
    "options": [
        "Review this version (get feedback)",
        "Generate DOCX/PDF from this version",
        "Compare to another version",
        "Download as JSON",
        "Use as base for new tailoring",
        "Delete this version"
    ]
})
```

### Step 4: Version Comparison

If user selects two versions to compare:

```python
version1 = get_user_selection(versions, "First version to compare")
version2 = get_user_selection(versions, "Second version to compare")

v1_json = Read(version1.file_path)
v2_json = Read(version2.file_path)

comparison = {
    "profile_summary": {
        "v1": v1_json.profile_summary,
        "v2": v2_json.profile_summary,
        "changed": v1_json.profile_summary != v2_json.profile_summary
    },
    "work_experience": compare_sections(v1_json.work_experience, v2_json.work_experience),
    "skills": compare_sections(v1_json.skills, v2_json.skills),
    "ats_keywords": {
        "v1": set(v1_json.metadata.ats_keywords),
        "v2": set(v2_json.metadata.ats_keywords),
        "added": set(v2_json.metadata.ats_keywords) - set(v1_json.metadata.ats_keywords),
        "removed": set(v1_json.metadata.ats_keywords) - set(v2_json.metadata.ats_keywords)
    }
}

response = f"""
🔄 **RESUME VERSION COMPARISON**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Version 1: {format_version_name(version1)}
Created: {format_date(version1.created_date)}

Version 2: {format_version_name(version2)}
Created: {format_date(version2.created_date)}

✏️  **PROFILE SUMMARY**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
"""

if comparison["profile_summary"]["changed"]:
    response += f"""
Version 1: {comparison["profile_summary"]["v1"][:100]}...

Version 2: {comparison["profile_summary"]["v2"][:100]}...
"""
else:
    response += "✓ No changes"

response += f"""

💼 **WORK EXPERIENCE**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Roles in V1: {len(v1_json.work_experience)}
Roles in V2: {len(v2_json.work_experience)}

{format_experience_comparison(comparison["work_experience"])}

🛠️  **SKILLS**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Technical Skills V1: {len(v1_json.skills.technical)}
Technical Skills V2: {len(v2_json.skills.technical)}

{format_skills_comparison(comparison["skills"])}

🔑 **ATS KEYWORDS**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Keywords V1: {len(comparison["ats_keywords"]["v1"])}
Keywords V2: {len(comparison["ats_keywords"]["v2"])}

Added Keywords:
{', '.join(comparison["ats_keywords"]["added"])}

Removed Keywords:
{', '.join(comparison["ats_keywords"]["removed"])}

📊 **SUMMARY OF CHANGES**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Sections Modified: {count_modified_sections(comparison)}
New Keywords: {len(comparison["ats_keywords"]["added"])}
Keywords Removed: {len(comparison["ats_keywords"]["removed"])}
"""

return response
```

### Step 5: Management Options

```python
management_action = AskUserQuestion({
    "question": "Version management:",
    "options": [
        "Delete old versions (keep only recent)",
        "Export version as JSON",
        "Backup all versions",
        "Rename version for clarity",
        "Done browsing"
    ]
})

if management_action == "delete":
    # List versions with safeguards
    deletable = [v for v in versions if v.version_id != "base-resume"]

    response = """
⚠️  **DELETE VERSIONS**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Select version(s) to delete (cannot be undone):
"""

    selected_for_deletion = AskUserQuestion({
        "question": "Delete these versions?",
        "options": format_deletion_options(deletable)
    })

    # Confirm deletion
    confirm = AskUserQuestion({
        "question": f"Really delete {len(selected_for_deletion)} version(s)? This cannot be undone.",
        "options": ["Yes, delete", "Cancel"]
    })

    if confirm == "delete":
        for version in selected_for_deletion:
            delete_file(version.file_path)
        response = "✅ Versions deleted successfully"

elif management_action == "export":
    selected_version = get_user_selection(versions)
    version_json = Read(selected_version.file_path)

    response = f"""
📦 **EXPORT VERSION**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Export Format:
"""

    export_format = AskUserQuestion({
        "question": "Choose format:",
        "options": [
            {"label": "JSON (for backup/transfer)", "description": ".json file"},
            {"label": "Copy to clipboard", "description": "Copy JSON to clipboard"}
        ]
    })
```

## Input/Output

### Input (from user)

```
User: "Show me all my resume versions"
OR
User: "What are my recent tailored resumes?"
OR
User: "Compare my base resume to the latest version"
```

### Output (version list)

```
📚 YOUR RESUME VERSIONS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Total Versions: 5

1. Senior Backend Engineer (Feb 8, 2026, 11:30 AM)
   Target: TechCorp, Inc.
   Skills: 42 technical, 8 soft
   Status: Ready

2. Backend Engineer - Startup (Feb 7, 2026, 3:45 PM)
   Target: StartupXYZ
   Skills: 38 technical, 6 soft
   Status: Ready

3. Full Stack Engineer (Feb 6, 2026, 2:20 PM)
   Target: Multiple roles
   Skills: 45 technical, 7 soft
   Status: Ready
```

## Examples

### Example 1: List All Versions

```
User: "Show me all my resume versions"

→ Display list of 5 versions with dates and target roles
→ Newest first
→ Include quick stats (skills, experience items)
→ Offer quick actions
```

### Example 2: Compare Two Tailored Versions

```
User: "Compare my versions for the backend engineer vs product manager roles"

→ Load both versions
→ Highlight differences:
  - Different profile summaries
  - Different keyword emphasis
  - Different skill ordering
  - Different experience bullet emphasis
→ Show what changed between them
```

### Example 3: Cleanup Old Versions

```
User: "Delete all versions older than 3 weeks"

→ Identify old versions
→ Confirm deletion (safety)
→ Delete files
→ Keep most recent version of each role
```

## Directory Structure

```
data/
├── base-resume.json
└── versions/
    ├── v_2026-02-08_143022.json (Senior Backend Engineer)
    ├── v_2026-02-07_154500.json (Startup Backend)
    ├── v_2026-02-06_142015.json (Full Stack)
    ├── v_2026-02-05_093045.json (Product Manager)
    └── v_2026-02-01_161230.json (Early version)
```

## Metadata in Version Files

Each version includes:
```json
{
  "metadata": {
    "version": "v_2026-02-08_143022",
    "last_updated": "2026-02-08T14:30:22Z",
    "tailored_for": "Senior Backend Engineer at TechCorp",
    "target_roles": ["Senior Backend Engineer", "Staff Engineer"],
    "ats_keywords": ["Python", "AWS", "Kubernetes", ...],
    "source_resume": "base-resume.json",
    "tailor_job_description_hash": "abc123..."
  }
}
```

## Management Best Practices

### Naming Convention

Versions use timestamp format: `v_YYYY-MM-DD_HHMMSS.json`

Example: `v_2026-02-08_143022.json`

**Advantages:**
- Unique and sortable
- Prevents conflicts
- Shows chronological order
- Easy to find recent versions

### Keeping Versions Organized

**1. Keep multiple versions (not just latest):**
- Different roles need different tailoring
- Easy to re-apply to similar roles
- Can revert to previous approach

**2. Delete versions older than 2 months:**
- Outdated resume information
- Unnecessary storage
- Keep disk clean

**3. Use version comparison:**
- Learn from previous tailoring
- Identify what worked
- Replicate successful patterns

### Backup Strategy

```python
# Export all versions regularly
backup_versions = {
    "date": current_date(),
    "versions": [
        {
            "file": version.file_path,
            "content": Read(version.file_path),
            "metadata": version.metadata
        }
        for version in versions
    ]
}

Write("backups/resume-backup-" + current_date() + ".json", backup_versions)
```

## Quality Checklist

Before returning version list, verify:
- [ ] All versions found in directory
- [ ] Metadata parsed correctly
- [ ] Dates formatted consistently
- [ ] File paths are correct
- [ ] Version count is accurate
- [ ] Sorted chronologically (newest first)
- [ ] Quick stats are calculated
- [ ] Action options are clear

## Tips for Version Management

1. **Use meaningful tailoring targets**: "Senior Backend Engineer at TechCorp" vs "Backend Engineer"
2. **Keep versions until you land the job**: You might want to reapply or reference what worked
3. **Compare before regenerating**: See what changed from last time
4. **Archive quarterly**: Move old versions to archive folder
5. **Test before deleting**: Download and verify before deletion

## References

- Tailored resume: `../tailored-resume/SKILL.md`
- Review resume: `../review-resume/SKILL.md`
- Generate document: `../generate-document/SKILL.md`

---

**Remember**: Each version represents work and learning. Keep versions you're proud of and that got interviews. Learn from what worked in previous versions.
