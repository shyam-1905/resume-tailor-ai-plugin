---
name: cover-letter
description: Generates tailored cover letters matching resume and job description. Creates 3-4 paragraph professional letters with compelling opening, relevant experience highlights, culture fit statement, and strong closing. Use this skill to create job application cover letters that complement your tailored resume.
---

# Cover Letter Skill

This skill generates professional, compelling cover letters tailored to specific job opportunities.

## Overview

When a user needs a cover letter, this skill:
1. Loads the target resume (tailored or base)
2. Extracts relevant job description or gathers job details
3. Analyzes resume and job fit
4. Generates 3-4 paragraph professional letter
5. Returns formatted text ready to use
6. Offers customization and refinement options

**Best used after**: `/tailored-resume` to ensure alignment

## Workflow

### Step 1: Gather Input Information

```python
# Get resume
resume = load_resume(
    source="latest_tailored" or user_specified
)

# Get job information
job_info_prompt = AskUserQuestion({
    "question": "How would you like to provide job details?",
    "options": [
        {"label": "Paste job description", "description": "Full job posting"},
        {"label": "Answer quick questions", "description": "I'll ask about the role"},
        {"label": "Use job details from resume", "description": "If resume was tailored"}
    ]
})

if user_pastes_job:
    job_description = get_user_input("Paste the job description")
else:
    job_info = gather_job_details({
        "company_name": ask("Company name?"),
        "job_title": ask("Job title?"),
        "key_responsibilities": ask("Main responsibilities?"),
        "required_skills": ask("Required skills?"),
        "company_culture": ask("Company culture or values? (optional)")
    })
    job_description = format_job_details(job_info)
```

### Step 2: Analyze Resume-Job Fit

```python
# Extract key information
job_keywords = extract_keywords(job_description)
resume_strengths = extract_best_achievements(resume)
matching_skills = find_resume_job_match(resume, job_keywords)

# Analyze fit
fit_analysis = {
    "skill_alignment": calculate_skill_match(resume, job_keywords),
    "experience_relevance": assess_experience_fit(resume, job_description),
    "culture_fit": identify_culture_indicators(job_description),
    "unique_value": identify_unique_strengths(resume, job_keywords)
}
```

### Step 3: Generate Cover Letter

Generate 3-4 paragraph letter:

```python
cover_letter = generate_letter({
    "company_name": extract_company_name(job_description),
    "job_title": extract_job_title(job_description),
    "hiring_manager": extract_manager_name(job_description) or "Hiring Manager",
    "user_name": resume.personal_info.name,
    "opening": generate_opening_paragraph(fit_analysis, job_description),
    "body": generate_body_paragraphs(resume_strengths, matching_skills, job_keywords),
    "closing": generate_closing_paragraph(culture_fit, enthusiasm)
})
```

### Step 4: Structure and Format

**Standard 3-4 Paragraph Format:**

**Paragraph 1 - Opening (3-4 sentences):**
- Name position applied for
- Where you found the job
- Brief statement of genuine interest
- Optional: One key value you bring

**Example:**
```
I am writing to express my strong interest in the Senior Backend Engineer
position at TechCorp. I was impressed by your company's commitment to
scalable infrastructure and open-source contributions. With 7+ years of
experience architecting high-performance systems and a deep passion for
cloud-native technologies, I am excited about the opportunity to contribute
to your engineering team.
```

**Paragraph 2 - Relevant Experience (4-5 sentences):**
- Highlight 1-2 most relevant achievements
- Show how experience matches job requirements
- Include specific metrics/outcomes
- Connect to company's needs

**Example:**
```
In my current role at HighScale Inc., I architected microservices handling
50M+ daily requests across 3 geographic regions using Python, AWS, and
Kubernetes—exactly the tech stack highlighted in your posting. When faced
with 500ms API latency affecting user experience, I led the optimization
effort that reduced response times by 65%, directly improving customer
satisfaction scores by 30%. This experience demonstrates the scalability
and performance focus I know TechCorp values.
```

**Paragraph 3 - Cultural Fit (3-4 sentences, optional):**
- Show understanding of company values
- Describe how your work style aligns
- Mention specific company initiatives if possible
- Express genuine enthusiasm

**Example:**
```
I deeply resonate with TechCorp's engineering philosophy of "simple,
scalable, sustainable." The blog post on your migration to event-driven
architecture resonated with work I completed last year. I'm also drawn to
your commitment to engineering excellence through code reviews and
continuous learning—values I've cultivated throughout my career.
```

**Paragraph 4 - Closing (2-3 sentences):**
- Reiterate enthusiasm
- Call to action (interview request)
- Thank you statement
- Contact information reminder

**Example:**
```
I would welcome the opportunity to discuss how my experience scaling
backend systems and leading high-performing teams can contribute to
TechCorp's mission. Thank you for considering my application. I'm happy
to provide references or discuss my work at your convenience.
```

### Step 5: Tone and Voice Guidelines

**DO:**
✅ Sound genuine and enthusiastic (not generic)
✅ Use specific examples and metrics
✅ Match the company's communication style
✅ Show knowledge of the company/role
✅ Demonstrate cultural alignment
✅ Keep tone professional but personable
✅ Be concise (3-4 paragraphs max)

**DON'T:**
❌ Use generic templates ("Dear Hiring Manager...")
❌ Repeat resume bullet points verbatim
❌ Be overly formal or stilted
❌ Make unsupported claims
❌ Bad-mouth previous employers
❌ Make it too long (exceeding 4 paragraphs)
❌ Use clichés ("I am a hard worker who is passionate about...")

### Step 6: Format Output

```python
formatted_letter = f"""
{date_today()}

{hiring_manager_name}
{company_name}
{company_address or ""}

Dear {hiring_manager_name or "Hiring Manager"},

{paragraph_1_opening}

{paragraph_2_experience}

{paragraph_3_culture_fit}

{paragraph_4_closing}

Sincerely,

{resume.personal_info.name}
{resume.personal_info.email}
{resume.personal_info.phone}
{resume.personal_info.linkedin_url or ""}
"""

return formatted_letter
```

### Step 7: Present and Offer Customization

```python
response = f"""
✅ **Cover Letter Generated!**

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
{formatted_letter}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 **What to do next:**
1. Copy the letter above
2. Review for any factual edits needed
3. Paste into your application or email
4. Save a copy for your records

💡 **Tips:**
- Personalize the hiring manager name if available
- Add company address if submitting via mail
- Adjust tone to match company culture
- Keep to 3-4 paragraphs maximum
- Include your contact info in signature

Need adjustments?
"""

follow_up = AskUserQuestion({
    "question": "Would you like to customize this letter?",
    "options": [
        "Adjust tone (more formal / more casual)",
        "Emphasize different experience",
        "Add specific company knowledge",
        "Shorten or expand",
        "It's perfect - I'm done"
    ]
})

if follow_up != "done":
    # Loop back to customization based on preference
    customize_letter(formatted_letter, follow_up)
```

## Input/Output

### Input (from user)

```
User: "Generate a cover letter for this job posting: [JD]"
OR
User: "Create a cover letter for the Senior Engineer role at TechCorp"
OR
User: "Cover letter to go with my tailored resume"
```

### Output (formatted letter)

```
[Date]

[Hiring Manager Name]
[Company Name]

Dear [Hiring Manager],

[Paragraph 1: Opening - position, interest, value proposition]

[Paragraph 2: Experience - relevant achievements with metrics]

[Paragraph 3: Culture fit - company values alignment]

[Paragraph 4: Closing - enthusiasm, call to action]

Sincerely,
[Your Name]
[Email]
[Phone]
```

## Examples

### Example 1: Senior Backend Engineer Role

**Input:**
```
Job: Senior Backend Engineer at CloudScale Inc.
Requirements: Python, AWS, Kubernetes, microservices, 5+ years
Resume: Tailored for backend engineering with 7 years experience
```

**Output:**
```
February 8, 2026

Hiring Team
CloudScale Inc.

Dear Hiring Manager,

I am writing to express my strong interest in the Senior Backend Engineer
position at CloudScale Inc. Your company's commitment to building
fault-tolerant distributed systems at scale resonates deeply with my
experience and career goals. With 7+ years of expertise architecting
production systems on AWS and a proven track record scaling backends to
serve millions of concurrent users, I am excited to contribute to your
engineering excellence.

In my current role at HighScale Inc., I architected microservices
powering 50M+ daily requests using Python, AWS (ECS, RDS, Lambda), and
Kubernetes. When tasked with reducing API latency that impacted our SLA,
I led optimization efforts that decreased response times by 65% and
costs by 40%, while maintaining 99.95% uptime. I've also mentored
4 junior engineers, establishing code review standards that became
company-wide best practices.

I'm particularly drawn to CloudScale's engineering philosophy prioritizing
"resilience, simplicity, and ownership." Your recent blog post on
Kubernetes cost optimization aligned perfectly with work I completed
last quarter. I'm committed to the same continuous learning culture
you foster.

I would welcome the opportunity to discuss how my experience scaling
backend systems and leading high-performing teams can contribute to
CloudScale's mission. Thank you for considering my application.

Sincerely,
John Smith
john@example.com
(555) 123-4567
linkedin.com/in/johnsmith
```

### Example 2: Product Manager Role (Non-Tech Company)

**Input:**
```
Job: Product Manager at RetailCorp
Requirements: Cross-functional leadership, metrics-driven, 5+ years
Resume: Product experience with B2B and B2C background
```

**Output:**
```
February 8, 2026

Hiring Team
RetailCorp

Dear Hiring Manager,

I am excited to apply for the Product Manager role at RetailCorp. Your
company's focus on delivering customer-centric shopping experiences
through innovation and data aligns perfectly with my product philosophy
and experience. With 6+ years of leading cross-functional teams and a
track record of shipping products generating $20M+ in revenue, I'm
confident I can drive meaningful impact at RetailCorp.

In my current role, I managed the full lifecycle of 3 B2B SaaS products,
each serving 200+ enterprise customers. By implementing data-driven
decision making, I increased feature adoption by 40% and improved
customer retention from 85% to 92%. I've consistently collaborated with
Engineering, Design, Sales, and Customer Success—translating customer
feedback into product strategy that moved the needle on both retention
and revenue.

RetailCorp's commitment to understanding customer needs deeply resonates
with my approach. Your case study on personalization boosting conversion
by 35% demonstrates the analytics-first mindset I bring to every product
decision. I'm eager to apply this methodology to your retail challenges.

I would welcome the chance to discuss how my product leadership and
metrics-driven approach can contribute to RetailCorp's continued growth.
Thank you for considering my application.

Sincerely,
Jane Doe
jane@example.com
(555) 987-6543
linkedin.com/in/janedoe
```

## Quality Checklist

Before returning letter, verify:
- [ ] Addressed to specific person (or "Hiring Manager" if unknown)
- [ ] 3-4 paragraphs exactly
- [ ] 250-400 words total (not too long)
- [ ] At least one specific metric/achievement
- [ ] Shows knowledge of company
- [ ] Matches resume highlights
- [ ] Professional tone without being stiff
- [ ] Call to action (request to discuss)
- [ ] Contact information included
- [ ] No typos or grammatical errors
- [ ] Sounds genuine, not templated

## Customization Options

### Tone Adjustments
**Formal** (Enterprise):
```
"I am writing to express my sincere interest in the opportunity..."
"My experience and qualifications align closely with your stated requirements..."
```

**Personable** (Startup):
```
"I'm genuinely excited about the Senior Engineer role at TechCorp..."
"Your approach to scalable systems resonates deeply with how I think about engineering..."
```

### Length Adjustments
**Shorter** (2 paragraphs - quick applications):
- Opening + experience/fit
- Closing

**Standard** (3-4 paragraphs):
- Opening
- Experience (primary achievements)
- Culture fit / Why this company
- Closing

**Extended** (5 paragraphs, for selective roles):
- Opening
- Experience highlight 1
- Experience highlight 2
- Culture fit
- Closing

### Emphasis Adjustments

**Emphasize Leadership:**
```
Focus paragraph 2 on team leadership, mentoring, and organizational impact
rather than technical achievements
```

**Emphasize Technical Depth:**
```
Focus paragraph 2 on specific technical challenges solved, architecture
decisions, and technical excellence
```

**Emphasize Business Impact:**
```
Focus paragraph 2 on revenue, cost savings, customer growth, or
market metrics rather than technical implementation
```

## Writing Tips

### 1. Start Strong
❌ "I am writing to apply for the position of..."
✅ "I'm excited about the Senior Engineer role at TechCorp, and your work on distributed systems particularly resonates with my experience..."

### 2. Show Specificity
❌ "I've worked with Python and cloud technologies."
✅ "I architected Python microservices on AWS handling 50M+ daily requests."

### 3. Connect to Company
❌ "I'm interested in working for your company."
✅ "Your blog post on Kubernetes cost optimization aligns with work I completed optimizing our infrastructure costs by 40%."

### 4. Use Active Voice
❌ "The optimization was led by me..."
✅ "I led the optimization effort that reduced latency by 65%."

### 5. End with Momentum
❌ "Thank you. I hope to hear from you."
✅ "I'd welcome the opportunity to discuss how my experience scaling systems can contribute to TechCorp's mission. I'm happy to meet at your convenience."

## References

- Resume tailoring: `../tailored-resume/SKILL.md`
- Document generation: `../generate-document/SKILL.md`
- ATS score: `../ats-score/SKILL.md`
- Review resume: `../review-resume/SKILL.md`

---

**Remember**: A cover letter is not a rehashing of your resume—it's your chance to tell the story of why you're genuinely excited about THIS job at THIS company. Make it personal, specific, and compelling.
