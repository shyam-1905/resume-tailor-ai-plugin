---
name: full-pipeline
description: End-to-end automation orchestrating: job description → tailored resume → quality review (with feedback loop) → final document generation. Complete resume application workflow in one command. Use this skill for fully automated resume optimization from job posting to submission-ready document.
---

# Full Pipeline Skill

This skill orchestrates the complete resume optimization workflow end-to-end.

## Overview

When a user provides a job description and wants everything done, this skill:
1. Takes the job description as input
2. Runs `tailored-resume` to create tailored version
3. Automatically reviews with `review-resume` for quality feedback
4. Optionally offers improvement loop (review → fix → re-review)
5. Generates final DOCX/PDF documents
6. Optionally creates matching cover letter
7. Returns complete submission package

**Perfect for**: Time-saving automation, batch job applications, ensuring consistency

## Workflow

### Step 1: Gather All Inputs

```python
# Welcome and context gathering
response = """
🚀 **FULL RESUME PIPELINE**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

This workflow will automatically:
1. Tailor your resume to the job description
2. Review quality and ATS compatibility
3. Generate submission-ready documents
4. Optionally create a cover letter

Let's get started!
"""

# Step 1: Get base resume
base_resume = load_base_resume()
if not base_resume:
    # Prompt user to create base resume
    response += """
I need your base resume first. Would you like to:
1. Create your base resume from scratch
2. Upload an existing resume
3. Paste your resume JSON
"""
    base_resume = get_base_resume_from_user()

# Step 2: Get job description
job_input = AskUserQuestion({
    "question": "How would you like to provide the job description?",
    "options": [
        {"label": "Paste job posting", "description": "I'll paste the full job description"},
        {"label": "Upload file", "description": "I have a DOCX or PDF job posting"},
        {"label": "Describe the role", "description": "I'll answer questions about it"}
    ]
})

job_description = get_job_description(job_input)

# Step 3: Get user preferences
preferences = AskUserQuestion({
    "question": "Pipeline preferences:",
    "options": [
        {
            "label": "Full automation (recommend)",
            "description": "Tailor → Review → Generate → Ready to submit"
        },
        {
            "label": "Tailor + Manual review",
            "description": "I'll review results before generating documents"
        },
        {
            "label": "With feedback loop",
            "description": "Review, then let me fix issues before final docs"
        }
    ]
})

# Step 4: Optional extras
extras = AskUserQuestion({
    "question": "Any additional documents?",
    "multiSelect": True,
    "options": [
        "Generate cover letter",
        "Generate LinkedIn summary",
        "Export version details"
    ]
})
```

### Step 2: Tailor Resume (Parallel Agents)

```python
print("Step 1/4: Tailoring resume to job requirements...")

# Spawn tailoring task
tailor_task = Task(
    subagent_type="general-purpose",
    description="Tailor resume to job description",
    prompt=f"""
Read the tailored-resume skill at: skills/tailored-resume/SKILL.md

Tailor this base resume to match this job description:

**Base Resume:**
{base_resume_json}

**Job Description:**
{job_description}

Follow the multi-agent tailoring workflow:
1. Parse job requirements
2. Spawn parallel sub-agents for each section
3. Combine tailored sections
4. Return complete tailored resume JSON

Return ONLY the full tailored resume JSON.
"""
)

tailored_resume = TaskOutput(tailor_task)

# Validate output
if not is_valid_resume(tailored_resume):
    raise ValueError("Tailored resume validation failed")

print("✅ Resume tailored successfully")
```

### Step 3: Review Quality (Automatic)

```python
print("Step 2/4: Analyzing resume quality and ATS compatibility...")

# Spawn review task
review_task = Task(
    subagent_type="general-purpose",
    description="Comprehensive resume review",
    prompt=f"""
Read the review-agent-core skill at: skills/_internal/review-agent-core/SKILL.md

Conduct comprehensive review of this tailored resume against the job requirements:

**Tailored Resume:**
{tailored_resume}

**Job Description:**
{job_description}

Provide detailed analysis including:
- ATS score (0-100)
- Keyword matching percentage
- Achievement quantification
- Grammar and style review
- Formatting validation
- Actionable recommendations prioritized by impact

Return the complete structured review.
"""
)

review_results = TaskOutput(review_task)
ats_score = review_results.ats_score

# Determine next step based on score
if preferences == "full_automation":
    proceed_to_generation = True
    feedback_offered = False

elif preferences == "manual_review":
    # Show user and ask if they want to proceed
    show_review_results(review_results)
    user_approval = AskUserQuestion({
        "question": "Ready to generate documents?",
        "options": ["Yes, proceed", "No, let me revise"]
    })
    proceed_to_generation = (user_approval == "yes")

elif preferences == "feedback_loop":
    # Offer improvement loop
    proceed_to_generation = offer_improvement_loop(review_results, tailored_resume)

print(f"✅ Resume reviewed - ATS Score: {ats_score}/100")
```

### Step 4: Improvement Loop (Optional)

```python
def offer_improvement_loop(review_results, current_resume):
    """
    Offer iterative improvement based on review feedback
    """
    ats_score = review_results.ats_score

    if ats_score >= 85:
        # Already good, just offer document generation
        response = f"""
✅ ATS Score: {ats_score}/100 (Excellent)

Your resume is already well-optimized. Ready to generate documents?
"""
        return AskUserQuestion({
            "question": response,
            "options": ["Generate documents now", "Make improvements anyway"]
        }) == "generate"

    # Show top recommendations
    top_recs = review_results.recommendations[:3]

    response = f"""
📊 Review Results: ATS {ats_score}/100

Top Improvements Available:
"""

    for i, rec in enumerate(top_recs, 1):
        response += f"""
{i}. {rec.issue} ({rec.time} to fix)
   → {rec.action}
"""

    response += """
Would you like to make these improvements?
"""

    user_choice = AskUserQuestion({
        "question": response,
        "options": [
            "Yes, help me improve",
            "Skip improvements, generate docs",
            "Manual improvements only"
        ]
    })

    if user_choice == "yes_help":
        # Offer guided improvement
        return run_guided_improvements(current_resume, top_recs)

    elif user_choice == "manual":
        # Let user make changes, then re-review
        print("Edit your resume JSON, then I'll re-review...")
        updated_resume = get_user_input("Updated resume JSON")
        re_review(updated_resume, review_results.job_description)
        return True

    else:
        # Skip and proceed
        return True
```

### Step 5: Generate Documents

```python
print("Step 3/4: Generating submission-ready documents...")

# Save tailored version first
saved_version = save_version(
    tailored_resume,
    f"{job_title}-{date_stamp}.json"
)

# Spawn document generation task
doc_task = Task(
    subagent_type="general-purpose",
    description="Generate DOCX and PDF",
    prompt=f"""
Read the generate-document skill at: skills/generate-document/SKILL.md

Generate DOCX and PDF documents from this resume:

**Resume JSON:**
{tailored_resume}

**Preferences:**
- Formats: DOCX, PDF
- Upload to Google Drive: Yes
- Filename: {saved_version.filename}

Follow the n8n workflow integration to:
1. Call n8n MCP endpoint with resume
2. Wait for document generation
3. Return Google Drive links

Return ONLY the response with document URLs.
"""
)

doc_results = TaskOutput(doc_task)
docx_link = doc_results.docx_url
pdf_link = doc_results.pdf_url
drive_folder = doc_results.folder_url

print(f"✅ Documents generated successfully")
```

### Step 6: Generate Optional Extras

```python
if "cover_letter" in extras:
    print("Generating cover letter...")

    cover_task = Task(
        subagent_type="general-purpose",
        description="Generate cover letter",
        prompt=f"""
Read the cover-letter skill at: skills/cover-letter/SKILL.md

Generate a compelling cover letter matching this resume and job:

**Resume:**
{tailored_resume}

**Job Description:**
{job_description}

Create a 3-4 paragraph professional cover letter with:
- Strong opening (position, genuine interest)
- Relevant experience highlight (metrics)
- Cultural fit (company alignment)
- Strong closing (call to action)

Return ONLY the formatted cover letter text.
"""
    )

    cover_letter = TaskOutput(cover_task)
    extras_generated["cover_letter"] = cover_letter

if "linkedin_summary" in extras:
    # Similar task for LinkedIn summary
    pass
```

### Step 7: Final Summary and Delivery

```python
print("Step 4/4: Preparing submission package...")

summary = f"""
✅ **PIPELINE COMPLETE!**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📊 **OPTIMIZATION RESULTS**
Position: {job_title}
Company: {company_name}
ATS Score: {ats_score}/100 ({get_score_status(ats_score)})

📄 **DOCUMENTS READY FOR SUBMISSION**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📥 Resume (DOCX): {docx_link}
📥 Resume (PDF):  {pdf_link}
📁 Google Drive:  {drive_folder}

"""

if "cover_letter" in extras:
    summary += f"""
📧 Cover Letter: (ready to copy/paste)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
{cover_letter[:200]}... [full letter below]

"""

summary += f"""

📋 **KEY METRICS**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Keyword Match: {review_results.keyword_match}%
Achievement Quantification: {review_results.quantification}%
Saved Version: {saved_version.path}

✨ **NEXT STEPS**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
1. Download the PDF and DOCX files
2. Review before submitting
3. For DOCX applications: Upload DOCX directly
4. For online forms: Use PDF or copy text as needed
5. Include cover letter where requested
6. Track this application with version ID: {saved_version.version_id}

💡 **TIPS**
- Keep the Google Drive folder for future reference
- Save this version ID if you get an interview follow-up
- Both DOCX and PDF are ATS-friendly
- Test PDF in target application to verify formatting

Done! Your submission package is ready.
"""

return summary
```

## Input/Output

### Input (from user)

```
User: "Run full pipeline for this job: [job description]"
OR
User: "I need everything ready to apply to this role: [JD]"
```

### Output (submission package)

```
✅ PIPELINE COMPLETE!

ATS Score: 88/100 (Excellent)

Documents:
- Resume.docx: [Download Link]
- Resume.pdf: [Download Link]
- Cover Letter: [Formatted text]

Ready to submit!
```

## Workflow Diagram

```
Job Description
      ↓
Tailor Resume (multi-agent)
      ↓
Review Quality & ATS Score
      ↓
Quality Check
  ├─ Score >= 85?
  ├─ Offer Improvements
  └─ User Decision
      ↓
Generate DOCX/PDF
      ↓
Optional: Generate Cover Letter
      ↓
Final Submission Package
```

## Performance & Timing

**Total Pipeline Duration**: 2-5 minutes

- **Tailoring**: 30-45 seconds (parallel agents)
- **Review**: 20-30 seconds (fast analysis)
- **Document Generation**: 20-30 seconds (n8n workflow)
- **Cover Letter** (optional): 15-20 seconds

**Factors affecting speed:**
- Job description length
- Resume complexity
- Network latency to n8n
- User approval decisions

## Quality Checkpoints

Pipeline includes automatic checkpoints:

1. **Base Resume Validation**: Ensure starting material is valid
2. **Tailored Resume Validation**: Verify structure and content
3. **ATS Score Minimum**: Flag if score is critically low
4. **Document Generation Confirmation**: Verify files created
5. **Link Verification**: Test download links work

## Error Handling

### Tailoring Failure

```python
if tailor_task.status == "failed":
    response = """
    ⚠️ Resume tailoring failed.

    This might be due to:
    - Invalid base resume format
    - Extremely long job description
    - Service temporary issue

    Options:
    1. Try again
    2. Use base resume directly
    3. Manual tailoring with /tailored-resume
    """
```

### Review Failure

```python
if review_task.status == "failed":
    response = """
    ⚠️ Review analysis failed.

    Your resume is still tailored, but I couldn't analyze quality.
    Proceeding to document generation...

    Recommend: Run /review-resume separately after generation
    """
    # Continue to document generation
```

### Document Generation Failure

```python
if doc_task.status == "failed":
    response = """
    ⚠️ Document generation failed.

    Your resume is tailored and reviewed, but documents couldn't
    be generated. This might be due to:
    - Google Drive connectivity issue
    - N8N service issue
    - Network connectivity

    Options:
    1. Try again
    2. Use /generate-document directly
    3. Use resume JSON directly (manual conversion)
    """
```

## Advanced Options

### Batch Pipeline (Multiple Jobs)

```python
# Future enhancement: Process multiple job descriptions
jobs = [
    "Senior Backend Engineer at TechCorp",
    "Backend Engineer at StartupXYZ",
    "Full Stack Engineer at OtherCo"
]

for job in jobs:
    run_full_pipeline(job)
    # Generates multiple tailored versions
```

### Custom Tailoring Parameters

```python
advanced_options = {
    "emphasis": "technical_depth" | "leadership" | "business_impact",
    "include_projects": True,
    "quantification_target": 85,  # Aim for 85%+ quantified bullets
    "keyword_match_target": 90,   # Aim for 90%+ keyword match
}
```

## Tips for Success

1. **Provide Complete Job Description**: Longer descriptions = better tailoring
2. **Keep Base Resume Updated**: Stale base = poor tailoring
3. **Review the Results**: Even automated pipelines benefit from human review
4. **Use Generated Version ID**: Track which job each version targets
5. **Save Documents Immediately**: Download and backup to local storage

## References

- Tailored resume: `../tailored-resume/SKILL.md`
- Review resume: `../review-resume/SKILL.md`
- Generate document: `../generate-document/SKILL.md`
- Cover letter: `../cover-letter/SKILL.md`
- ATS score: `../ats-score/SKILL.md`
- Resume versions: `../resume-versions/SKILL.md`

---

**Remember**: The pipeline is fully automated, but your human judgment at key decision points ensures quality. When in doubt, review before submitting.
