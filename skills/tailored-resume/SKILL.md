---
name: tailored-resume
description: Multi-agent resume tailoring system. Automatically tailor your base resume to match specific job descriptions using parallel AI agents for work experience, skills, and profile summary sections. Use this skill whenever the user wants to customize their resume for a job posting, adapt their resume to a job description, tailor their experience to match requirements, or create a targeted resume version. Triggers include mentioning job descriptions, job postings, applications, or wanting to tailor/customize/adapt their resume.
---

# Resume Tailoring Skill

This skill orchestrates multi-agent resume tailoring to match job descriptions with high precision and ATS optimization.

## Overview

When a user provides a job description, this skill:
1. Loads or requests the base resume JSON
2. Parses the job description to extract key requirements
3. Spawns parallel sub-agents to tailor each resume section
4. Combines the tailored sections into a cohesive resume
5. Returns the tailored resume JSON for further processing

## Prerequisites

Before starting, you need:
- **Base resume JSON**: Check `../../../data/base-resume.json`
- **Job description**: From the user's message
- If base resume doesn't exist, ask the user to provide it

## Workflow

### Step 1: Locate Base Resume

```python
base_resume_path = "../../../data/base-resume.json"

# Check if base resume exists
if not file_exists(base_resume_path):
    # Ask user to provide their base resume
    response = AskUserQuestion(questions=[{
        "question": "I don't have your base resume yet. How would you like to provide it?",
        "header": "Resume Source",
        "multiSelect": false,
        "options": [
            {"label": "I'll paste the JSON now", "description": "Paste complete resume JSON"},
            {"label": "Upload a file", "description": "I have a JSON file to upload"},
            {"label": "Help me create one", "description": "Guide me through creating my base resume"},
            {"label": "I have it in another format", "description": "I have DOCX/PDF resume to convert"}
        ]
    }])

    # Handle the response and create base-resume.json
    # For now, if user pastes JSON, save it
    # If user needs help, guide them through the schema
```

### Step 2: Parse Job Description

Extract key information from the job description:

```python
job_analysis = {
    "job_title": "Extract from description",
    "company": "Extract if mentioned",
    "required_skills": ["List of must-have technical skills"],
    "preferred_skills": ["List of nice-to-have skills"],
    "key_responsibilities": ["Main job duties"],
    "experience_level": "Junior/Mid/Senior",
    "industry": "Tech/Finance/Healthcare/etc",
    "keywords": ["ATS keywords to prioritize"],
    "soft_skills": ["Leadership, communication, etc"],
    "certifications": ["Any mentioned certifications"]
}
```

**How to parse**: Read the job description carefully and extract:
- Explicit requirements ("must have", "required", "3+ years")
- Implicit needs (from responsibilities and company description)
- ATS keywords (repeated terms, technical stack, industry jargon)
- Cultural fit indicators (values, work style mentioned)

### Step 3: Spawn Parallel Tailoring Agents

Launch sub-agents for each major resume section. Each agent receives:
- The base section content
- The job analysis
- Specific tailoring instructions

**Use the Task tool to spawn agents in parallel:**

```python
# Spawn work experience agent
work_exp_task = Task(
    subagent_type="general-purpose",
    description="Tailor work experience section",
    prompt=f"""
Read the work experience agent skill at: skills/_internal/work-experience-agent/SKILL.md

Tailor the work experience section using these inputs:

**Base Work Experience:**
{base_resume.work_experience}

**Job Requirements:**
{job_analysis}

Follow the instructions in the work-experience-agent skill to produce tailored work experience.
Return ONLY the tailored JSON for the work_experience array.
"""
)

# Spawn skills agent
skills_task = Task(
    subagent_type="general-purpose",
    description="Tailor skills section",
    prompt=f"""
Read the skills agent skill at: skills/_internal/skills-agent/SKILL.md

Tailor the skills section using these inputs:

**Base Skills:**
{base_resume.skills}

**Job Requirements:**
{job_analysis}

Follow the instructions in the skills-agent skill to produce tailored skills.
Return ONLY the tailored JSON for the skills object.
"""
)

# Spawn profile summary agent
profile_task = Task(
    subagent_type="general-purpose",
    description="Tailor profile summary",
    prompt=f"""
Read the profile summary agent skill at: skills/_internal/profile-summary-agent/SKILL.md

Tailor the profile summary using these inputs:

**Base Profile:**
{base_resume.profile_summary}

**Base Experience:** (for context)
{base_resume.work_experience}

**Job Requirements:**
{job_analysis}

Follow the instructions in the profile-summary-agent skill to produce a tailored summary.
Return ONLY the tailored profile_summary string.
"""
)

# Spawn projects agent (if projects exist)
if base_resume.projects:
    projects_task = Task(
        subagent_type="general-purpose",
        description="Tailor projects section",
        prompt=f"""
Read the projects agent skill at: skills/_internal/projects-agent/SKILL.md

Tailor the projects section using these inputs:

**Base Projects:**
{base_resume.projects}

**Job Requirements:**
{job_analysis}

Follow the instructions in the projects-agent skill to produce tailored projects.
Return ONLY the tailored JSON for the projects array.
"""
    )
```

**IMPORTANT**: Wait for all agents to complete before proceeding. Use TaskOutput to retrieve results.

### Step 4: Combine Tailored Sections

Once all agents complete:

```python
# Retrieve results from each agent
tailored_work_exp = TaskOutput(work_exp_task)
tailored_skills = TaskOutput(skills_task)
tailored_profile = TaskOutput(profile_task)
tailored_projects = TaskOutput(projects_task) if projects_task else base_resume.projects

# Construct the tailored resume
tailored_resume = {
    "personal_info": base_resume.personal_info,  # Never modify personal info
    "profile_summary": tailored_profile,
    "work_experience": tailored_work_exp,
    "skills": tailored_skills,
    "education": base_resume.education,  # Usually unchanged unless job specifies education requirements
    "projects": tailored_projects,
    "publications": base_resume.publications,  # Usually unchanged
    "awards": base_resume.awards,  # Usually unchanged
    "volunteer": base_resume.volunteer,  # Can be tailored if relevant to job
    "metadata": {
        "version": generate_version_id(),  # e.g., "v_2026-02-07_123456"
        "last_updated": current_timestamp(),
        "tailored_for": f"{job_analysis.job_title} at {job_analysis.company}",
        "target_roles": [job_analysis.job_title],
        "ats_keywords": job_analysis.keywords
    }
}
```

### Step 5: Validate and Save

Validate the tailored resume against the schema:

```python
# Read the schema
schema = Read("../../../data/resume-schema.json")

# Validate structure (basic checks)
required_fields = ["personal_info", "profile_summary", "work_experience", "skills", "education"]
for field in required_fields:
    if field not in tailored_resume:
        raise ValueError(f"Missing required field: {field}")

# Save the tailored version
version_id = tailored_resume.metadata.version
versions_dir = "../../../data/versions"
output_path = f"{versions_dir}/{version_id}.json"

Write(file_path=output_path, content=json.dumps(tailored_resume, indent=2))
```

### Step 6: Return to User

Provide the user with:
1. **File path** to the tailored resume JSON
2. **Summary** of key changes made
3. **Next steps** (review or generate document)

```python
summary = f"""
✅ **Resume Tailored Successfully!**

**Tailored for:** {job_analysis.job_title} at {job_analysis.company}
**Version ID:** {version_id}
**Saved to:** {output_path}

**Key Changes:**
- Profile summary: Emphasized {top_keywords_used}
- Work experience: Highlighted {relevant_achievements}
- Skills: Prioritized {matching_skills}
- ATS keywords: Included {len(job_analysis.keywords)} critical terms

**Next Steps:**
- `/review-resume` - Get ATS score and quality feedback
- `/generate-document` - Create DOCX and PDF documents
- `/full-pipeline` - If you want to redo with review included
"""

return summary
```

## Error Handling

### Base Resume Missing
If base resume doesn't exist, guide the user to create one:
1. Offer to read their current resume from a file
2. Help them convert from DOCX/PDF to JSON
3. Guide them through filling out the schema manually

### Job Description Too Vague
If the job description lacks specific requirements:
- Ask clarifying questions about key skills needed
- Look up similar job postings online to infer requirements
- Make conservative tailoring decisions (don't over-tailor)

### Agent Failures
If any sub-agent fails:
- Log the error
- Fall back to using the base section content unchanged
- Notify the user which sections weren't tailored
- Continue with remaining sections

## Tips for Quality Tailoring

1. **Keyword Optimization**: Ensure ATS keywords appear naturally 2-3 times
2. **Quantify Achievements**: Agents should add metrics where possible
3. **Relevance Filtering**: De-emphasize or remove irrelevant experience
4. **Action Verbs**: Use strong action verbs matching the job description
5. **Cultural Fit**: Mirror the company's language and values
6. **Honesty**: NEVER fabricate experience; only reframe existing content

## Performance Notes

- **Parallel execution**: All section agents run simultaneously for speed
- **Token efficiency**: Each agent sees only its relevant section
- **Caching**: Base resume is read once and distributed to agents
- **Validation**: Schema validation happens after assembly, not per-section

## References

- Resume JSON schema: `../../../data/resume-schema.json`
- Work experience agent: `../_internal/work-experience-agent/SKILL.md`
- Skills agent: `../_internal/skills-agent/SKILL.md`
- Profile summary agent: `../_internal/profile-summary-agent/SKILL.md`
- Projects agent: `../_internal/projects-agent/SKILL.md`

---

**Remember**: The goal is to make the resume shine for this specific job while maintaining absolute honesty and accuracy. Reframe, emphasize, and reorder—but never invent.
