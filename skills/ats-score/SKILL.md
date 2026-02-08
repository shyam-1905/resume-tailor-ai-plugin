---
name: ats-score
description: Quick ATS compatibility analysis without full review. Returns ATS score (0-100) plus top 3-5 keyword and optimization recommendations in under 30 seconds. Use this skill for fast ATS feedback before full review or document generation.
---

# ATS Score Skill

This skill provides rapid ATS compatibility assessment with actionable optimization recommendations.

## Overview

When a user needs quick ATS feedback, this skill:
1. Loads the target resume JSON
2. Performs fast ATS analysis (no heavy review)
3. Returns ATS score with key metrics
4. Provides 3-5 prioritized recommendations
5. Completes in under 30 seconds

**Perfect for**: Pre-submission checks, quick optimization, comparing resume versions

## Workflow

### Step 1: Get Resume to Analyze

```python
# Quickly determine which resume to analyze
resume_source = identify_resume_source()
# Priority: recent tailored > base resume > ask user

if resume_source == "unknown":
    resume_prompt = AskUserQuestion({
        "question": "Quick check: which resume should I analyze?",
        "options": [
            "My latest tailored version",
            "My base resume",
            "Provide resume JSON"
        ]
    })

resume_json = load_resume(resume_source)
```

### Step 2: Fast ATS Analysis

Perform quick (not comprehensive) checks:

```python
# ATS Score Calculation - Fast Track (no detailed agent)

# 1. Structure Check (15 points max)
structure_points = 0
if is_valid_json(resume_json): structure_points += 5
if has_required_sections(resume_json): structure_points += 5
if no_excessive_nesting(resume_json): structure_points += 5

# 2. Keyword Density (20 points max)
keywords = extract_technical_keywords(resume_json)
keyword_points = min(20, len(keywords) * 2)  # Max 20 points

# 3. Content Completeness (25 points max)
completion = calculate_section_completion(resume_json)
completion_points = int(completion * 25)  # Scale to 25

# 4. Formatting Simplicity (20 points max)
has_special_chars = detect_special_characters(resume_json)
formatting_points = 20 if not has_special_chars else 10

# 5. Scanability (20 points max)
bullet_count = count_bullets(resume_json)
scanability_points = 20 if bullet_count >= 15 else 10

# Total ATS Score
ats_score = structure_points + keyword_points + completion_points + formatting_points + scanability_points
ats_score = min(100, max(0, ats_score))
```

### Step 3: Extract Top Keywords

```python
# Get all technical keywords from resume
keywords = {
    "technical": extract_from_skills_section(resume_json),
    "from_experience": extract_keywords_from_bullets(resume_json),
    "certifications": extract_cert_names(resume_json)
}

# Count keyword frequencies
keyword_freq = count_keyword_occurrences(keywords)
top_keywords = sort_by_frequency(keyword_freq)[:10]

# Flag missing common keywords
common_keywords = get_industry_keywords(resume_json.experience_level)
missing_keywords = [k for k in common_keywords if k not in keywords]
```

### Step 4: Generate Quick Recommendations

```python
recommendations = []

# Recommendation 1: Most impactful quick win
if has_unquantified_bullets:
    recommendations.append({
        "priority": 1,
        "category": "Quantification",
        "issue": f"Found {unquantified_count} bullets without metrics",
        "action": "Add numbers, percentages, or impact metrics to key achievements",
        "time": "5-10 minutes",
        "impact": "High - improves ATS relevance by 5-10 points"
    })

# Recommendation 2: Keyword gaps
if missing_critical_keywords:
    recommendations.append({
        "priority": 2,
        "category": "Keywords",
        "issue": f"Missing {len(missing_critical)} high-value keywords",
        "action": f"Add {missing_critical[0]} and {missing_critical[1]} to relevant sections",
        "time": "2-3 minutes",
        "impact": "Medium - improves keyword match by 10-15%"
    })

# Recommendation 3: Formatting issues
if formatting_issues_found:
    recommendations.append({
        "priority": 3,
        "category": "Formatting",
        "issue": "Inconsistent date or skill formatting detected",
        "action": "Standardize all dates to YYYY-MM format",
        "time": "5 minutes",
        "impact": "Medium - improves ATS parsing reliability"
    })

# Limit to 5 max for speed
return recommendations[:5]
```

### Step 5: Present Results

```python
# Quick, scannable presentation
response = f"""
⚡ **ATS SCORE QUICK CHECK**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

ATS Score: {ats_score}/100
Status: {get_status(ats_score)}

{get_score_explanation(ats_score)}

📍 **TOP 5 ATS KEYWORDS DETECTED**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
{format_top_keywords(top_keywords[:5])}

⚠️  **TOP RECOMMENDATIONS** (Quick Wins)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
"""

for i, rec in enumerate(recommendations, 1):
    response += f"""
{i}. [{rec.category}] {rec.issue}
   → {rec.action}
   ⏱  {rec.time}  |  Impact: {rec.impact}
"""

response += f"""

✨ **NEXT STEPS**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
- Implement top recommendation in ~5 minutes
- Rerun `/ats-score` to check improvement
- Use `/review-resume` for comprehensive analysis
- Use `/generate-document` when ready to submit
"""

return response
```

### Step 6: Optional Job-Specific Analysis

```python
# If user wants to compare against a specific job
job_check = AskUserQuestion({
    "question": "Want to check keyword match against a job description?",
    "options": [
        {"label": "Yes, here's the job posting", "description": "Quick keyword match check"},
        {"label": "No thanks", "description": "Just show the general ATS score"}
    ]
})

if user_provides_job_description:
    job_keywords = extract_keywords_from_job(job_description)
    matched = find_matching_keywords(resume_keywords, job_keywords)
    match_percentage = (len(matched) / len(job_keywords)) * 100

    response += f"""

🎯 **JOB-SPECIFIC KEYWORD MATCH**
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Match Rate: {match_percentage}%
Matched Keywords: {', '.join(matched)}
Missing Keywords: {', '.join(set(job_keywords) - set(matched))}

Recommendation: {get_keyword_match_recommendation(match_percentage)}
"""
```

## Input/Output

### Input (from user)

```
User: "Quick ATS check on my resume"
OR
User: "What's my ATS score for this job posting?"
OR
User: "Check ATS on my latest version - do I need to improve before applying?"
```

### Output (fast results)

```
⚡ ATS SCORE: 82/100
Status: Good - Ready to Submit

Top Keywords: Python, AWS, Microservices, Docker, Leadership
Missing Keywords: Kubernetes

Top 3 Quick Wins:
1. Quantify 5 achievement bullets (+5 ATS points)
2. Add "Kubernetes" to skills section (+3 ATS points)
3. Fix date format inconsistency (+2 ATS points)

Estimated time to implement: 10 minutes
```

## Examples

### Example 1: Base Resume Quick Check

```
User: "Quick ATS check on my base resume"

→ Score: 72/100 - "Fair"
→ Top Keywords: Python (4x), AWS (2x), React (3x)
→ Top Recommendations:
  1. Add 8 missing metrics to achievement bullets
  2. Include soft skills section
  3. Standardize capitalization in skill names
→ Estimated improvement: +10 points
```

### Example 2: Job-Specific Quick Analysis

```
User: "Check my resume against this Senior Backend Engineer role"

→ Score: 78/100 - "Good"
→ Job Keywords: Python, AWS, Kubernetes, Microservices, Leadership
→ Match: 80% (4 of 5 keywords found)
→ Missing: Kubernetes
→ Recommendation: "Add 'Kubernetes' to skills section to reach 100% match"
→ Time to fix: 2 minutes
```

### Example 3: Compare Multiple Versions

```
User: "Check ATS scores for my base resume vs latest tailored version"

Base Resume: 72/100
Latest Tailored: 88/100
Improvement: +16 points

Key improvements in tailored:
- More keywords added (+8 points)
- Better quantification (+5 points)
- Improved formatting (+3 points)
```

## Score Interpretation Guide

### 90-100: Excellent ✅
Resume is highly ATS-optimized and ready to submit. Minimal improvements possible.

### 70-89: Good ✅
Resume is generally ATS-friendly. 1-2 quick improvements could help. Safe to submit.

### 50-69: Fair ⚠️
Resume has several ATS issues. Recommended: Make quick improvements before applying.

### 30-49: Poor ❌
Resume has significant ATS problems. Recommended: Run `/review-resume` for detailed guidance.

### 0-29: Critical ❌
Resume needs substantial work. Recommended: Use `/tailored-resume` to restructure.

## Performance

**Speed Target**: Under 30 seconds from input to output

**Optimization Techniques:**
1. Skip comprehensive grammar check (use `/review-resume` for that)
2. Skip detailed keyword matching without job description
3. Use simple scoring rules instead of complex analysis
4. Return top 5 recommendations only (not all issues)
5. Provide links to deeper analysis tools

## Quick Wins Priority Order

### Tier 1 (Easy, High Impact):
1. Add missing keywords - Edit text, 2-5 minutes
2. Quantify unquantified bullets - Find numbers, 5-10 minutes
3. Fix date format consistency - Global find/replace, 2-3 minutes

### Tier 2 (Moderate, Medium Impact):
1. Improve action verb consistency - Rewrite bullets, 10-15 minutes
2. Add soft skills section - New section, 5 minutes
3. Reorganize skills by relevance - Reorder, 5 minutes

### Tier 3 (Time-Consuming, Lower Impact):
1. Add quantification to all bullets - Comprehensive rewrite, 20+ minutes
2. Refactor achievements with STAR method - Deep revision, 30+ minutes

## When to Use Each Skill

| Need | Use This Skill | Alternative |
|------|---|---|
| Quick ATS check before applying | `/ats-score` | — |
| Comprehensive feedback + recommendations | — | `/review-resume` |
| Job-specific tailoring | — | `/tailored-resume` |
| Multiple detailed analyses | — | `/full-pipeline` |
| Final document generation | — | `/generate-document` |

## Tips for Maximum Impact

1. **Fix Top Recommendation First**: Highest ROI for time invested
2. **Recheck After Each Fix**: Watch ATS score improve in real-time
3. **Use Job Descriptions**: Best way to identify critical keywords
4. **Combine with Full Review**: Quick score, then deep dive if needed
5. **Before Major Applications**: Run ATS check 24 hours before applying

## References

- Full review: `../review-resume/SKILL.md`
- Review agent: `../_internal/review-agent-core/SKILL.md`
- Document generation: `../generate-document/SKILL.md`
- Tailoring: `../tailored-resume/SKILL.md`

---

**Remember**: ATS score is not everything, but it's a good proxy for resume health. Quick improvements here can have outsized impact on application success.
