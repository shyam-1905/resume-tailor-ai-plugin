---
name: review-resume
description: Comprehensive resume analysis and quality assessment. Provides ATS score (0-100), keyword matching analysis, achievement quantification metrics, grammar and formatting review, and actionable improvement recommendations with priority ranking. Use this skill when the user wants feedback on their resume, quality checks before submission, or ATS optimization insights.
---

# Resume Review Skill

This skill provides comprehensive, actionable resume feedback using advanced analysis of ATS compatibility, content quality, and job alignment.

## Overview

When a user needs resume feedback, this skill:
1. Loads the target resume JSON (from user or recent tailored version)
2. Optionally ingests a job description for keyword analysis
3. Spawns the review-agent-core to conduct detailed analysis
4. Synthesizes results into actionable feedback
5. Returns comprehensive report with ATS score and recommendations

## Prerequisites

Before starting, you need:
- **Resume JSON**: User's resume, tailored resume, or base resume
- **Job Description** (optional): For keyword-matching analysis
- If neither exists, ask user to provide or point to a file

## Workflow

### Step 1: Identify Resume to Review

```python
# Determine which resume to analyze
resume_options = {
    "recent_tailored": check_for_recent_version(),  # Most recent file in data/versions/
    "base_resume": check_if_exists("../../../data/base-resume.json"),
    "user_provided": wait_for_user_input(),
}

# Get resume JSON
if user_specifies_version:
    resume_path = f"../../../data/versions/{version_id}.json"
    resume = Read(resume_path)
elif recent_tailored_exists:
    # Use most recently modified version
    resume_files = list_files("../../../data/versions/")
    latest = sort_by_timestamp(resume_files)[-1]
    resume = Read(latest)
else:
    # Ask user to provide
    resume_prompt = AskUserQuestion({
        "question": "Which resume would you like me to review?",
        "options": [
            "I'll provide my resume JSON",
            "I want to review my latest tailored version",
            "Review my base resume"
        ]
    })
```

### Step 2: Get Optional Job Description

```python
job_description = None

user_job_input = AskUserQuestion({
    "question": "Want me to analyze keyword matching against a job description? (optional)",
    "options": [
        {"label": "Yes, here's the job posting", "description": "Paste or upload job description"},
        {"label": "No, just review the resume", "description": "General quality review only"}
    ]
})

if user_wants_job_analysis:
    job_description = get_job_description_from_user()
```

### Step 3: Spawn Review Agent

Use the review-agent-core sub-agent:

```python
review_task = Task(
    subagent_type="general-purpose",
    description="Comprehensive resume review and ATS analysis",
    prompt=f"""
Read the review-agent-core skill at: skills/_internal/review-agent-core/SKILL.md

Conduct a comprehensive review of this resume:

**Resume to Review:**
{resume_json}

**Job Description (if provided):**
{job_description if job_description else "None - conduct general quality review"}

**Requested Focus Areas:**
- ATS compatibility score (0-100)
- Keyword density and matching
- Achievement quantification percentage
- Grammar and style consistency
- Formatting validation
- Overall consistency across sections

Follow the instructions in review-agent-core to provide detailed analysis.
Return the complete structured review as shown in that skill's Output Format section.
"""
)

review_results = TaskOutput(review_task)
```

### Step 4: Synthesize and Present Results

Format results for user readability:

```python
# Extract key metrics
ats_score = review_results.ats_score
keyword_match = review_results.keyword_analysis.match_percentage if review_results.keyword_analysis else None
quantification = review_results.quantification_analysis.quantification_percentage
top_recommendations = review_results.recommendations[:3]  # Top 3 by priority

# Build response
response = f"""
╔════════════════════════════════════════════════════════════════╗
║                    RESUME REVIEW REPORT                        ║
╚════════════════════════════════════════════════════════════════╝

📊 KEY METRICS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

ATS Score:              {ats_score}/100
Status:                 {get_score_status(ats_score)}

"""

if keyword_match:
    response += f"Keyword Match:         {keyword_match}% of required keywords\n"
    response += f"Matched Keywords:      {', '.join(review_results.keyword_analysis.matched_keywords[:5])}\n"

response += f"Achievement Metrics:   {quantification}% of bullets quantified\n"

response += f"""

🎯 TOP RECOMMENDATIONS (Priority Order)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

"""

for i, rec in enumerate(top_recommendations, 1):
    response += f"""
{i}. [{rec.category}] {rec.issue}
   Action: {rec.action}
   Impact: {rec.impact}
"""

response += f"""

📋 DETAILED ANALYSIS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

STRENGTHS:
{format_list(review_results.summary.strengths)}

AREAS FOR IMPROVEMENT:
{format_list(review_results.summary.weaknesses)}

KEY IMPROVEMENTS (in priority order):
{format_list(review_results.summary.key_improvements)}

"""

# Add specific issues only if significant
if review_results.grammar_issues:
    response += f"""
⚠️  GRAMMAR & STYLE ISSUES ({len(review_results.grammar_issues)} found)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
{format_issues(review_results.grammar_issues[:3])}  {('...' + str(len(review_results.grammar_issues) - 3) + ' more') if len(review_results.grammar_issues) > 3 else ''}
"""

if review_results.formatting_issues:
    response += f"""
🔧 FORMATTING ISSUES ({len(review_results.formatting_issues)} found)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
{format_issues(review_results.formatting_issues[:2])}
"""

response += f"""

✅ NEXT STEPS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1. Address the top 3 recommendations above
2. Implement formatting fixes to improve ATS score
3. Use `/generate-document` to create DOCX/PDF for final submission
4. Or run `/full-pipeline` with job description for automated tailoring + review cycle

Need detailed feedback on any specific section?
"""

return response
```

### Step 5: Offer Follow-Up Options

```python
follow_up = AskUserQuestion({
    "question": "What would you like to do next?",
    "options": [
        {
            "label": "Fix recommendations and re-review",
            "description": "I'll help you update the resume and run another review"
        },
        {
            "label": "Generate DOCX/PDF documents",
            "description": "Create final formatted documents for submission"
        },
        {
            "label": "Tailor for a specific job",
            "description": "Automatically tailor this resume to a job description"
        },
        {
            "label": "Deep dive into a specific section",
            "description": "Get detailed feedback on skills, experience, or another section"
        }
    ]
})

# Handle selection
if follow_up == "re_review":
    # Edit flow - update resume and re-review
elif follow_up == "generate":
    # Trigger generate-document skill
elif follow_up == "tailor":
    # Trigger tailored-resume skill
elif follow_up == "deep_dive":
    # Provide section-specific analysis
```

## Input/Output

### Input (from user conversation)

```
User: "Review my resume for ATS optimization"
OR
User: "Check my resume against this job description: [JD]"
OR
User: "How's my tailored resume for the Senior Engineer role?"
```

### Output (report structure)

```
ATS Score: 82/100
Keyword Match: 78% (6 of 8 required keywords)
Quantification: 66.7% (16 of 24 bullets have metrics)

Top 3 Recommendations:
1. [Keywords] Add "Kubernetes" to skills section
2. [Quantification] Add metrics to 8 achievement bullets
3. [Grammar] Fix verb tense consistency in work experience

Detailed feedback with examples and specific actions...
```

## Examples

### Example 1: General Resume Review

```
User: "Review my base resume"

→ System analyzes resume without job context
→ ATS Score: 75/100
→ No keyword matching (generic review)
→ Quantification: 65%
→ Finds 3 grammar issues, 2 formatting inconsistencies
→ Recommends: "Quantify achievements, fix date format consistency"
→ Suggests: `/tailored-resume` for job-specific optimization
```

### Example 2: Resume + Job Description Review

```
User: "Review my resume against this AWS Senior Engineer role"
[Pastes job description with Python, AWS, Kubernetes, microservices keywords]

→ System analyzes both resume and job requirements
→ ATS Score: 78/100
→ Keyword Match: 75% (3 of 4 critical keywords: Python ✓, AWS ✓, microservices ✓, Kubernetes ✗)
→ Quantification: 70%
→ Specific Recommendation: "Add 'Kubernetes' to skills section to improve match to 100%"
→ Impact: "Would significantly improve ATS ranking for this specific role"
```

### Example 3: Review After Tailoring

```
User: "Review the resume I just tailored"

→ System detects recent tailored version
→ ATS Score: 88/100 (improved from 75)
→ Keyword Match: 95% (tailoring added relevant keywords)
→ Quantification: 85% (tailoring added metrics)
→ Feedback: "Excellent improvement from tailoring process"
→ Suggests: `/generate-document` to create final submission
```

## Quality Checklist

Before delivering review results, verify:
- [ ] ATS score is realistic and justified
- [ ] All major sections reviewed
- [ ] Keyword analysis is accurate (if job description provided)
- [ ] Grammar issues are specific with examples
- [ ] Recommendations are actionable and prioritized
- [ ] Quantification percentage is correct
- [ ] Report is comprehensive but scannable
- [ ] Next steps are clear

## Error Handling

### Resume Not Found
```
If base resume doesn't exist:
→ Ask user to provide it
→ Offer to guide creation process
→ Or accept tailored resume from recent versions
```

### Job Description Too Vague
```
If job description is unclear:
→ Still perform general review
→ Explain: "Keyword analysis limited without specific requirements"
→ Ask user to provide more details if needed
```

### Review Agent Failure
```
If sub-agent fails:
→ Provide best-effort generic review
→ Explain what analysis was incomplete
→ Offer manual assistance or retry option
```

## Tips for Excellent Review

1. **Be Specific**: "Good job quantifying most achievements" tells them they're on track. "Missing metrics on 8 bullets in work experience—specifically 'Led team' needs team size and project count" tells them how to improve.

2. **Provide Context**: "Your quantification is 66.7%; industry standard for tech roles is 75-85%" gives perspective.

3. **Prioritize Ruthlessly**: Top 3 recommendations only. More is overwhelming.

4. **Balance Critique**: Acknowledge strengths first. "You've got strong structure and good keyword coverage. Here's what we can improve..."

5. **Show Impact**: "Adding 'Kubernetes' would improve your keyword match from 75% to 100% for AWS roles" connects action to outcome.

6. **Make It Actionable**: Not "improve grammar" but "fix 'manage' to 'managed' in work experience bullets (3 instances in roles 2 and 3)."

## References

- Internal review agent: `../_internal/review-agent-core/SKILL.md`
- Resume schema: `../../../data/resume-schema.json`
- Tailored resume skill: `../tailored-resume/SKILL.md`
- Document generation: `../generate-document/SKILL.md`

---

**Remember**: Your job is not to critique, but to guide improvement. Every recommendation should answer: "Why does this matter?" and "How do I fix it?"
