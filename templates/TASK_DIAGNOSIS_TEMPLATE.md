# Task #[N] Diagnosis Report

**Task**: [Task Title]  
**Status**: [IN PROGRESS|BLOCKED|COMPLETED]  
**Date**: YYYY-MM-DD  
**Diagnosed By**: [Name/Agent]

---

## Problem Statement

### Issue Description
[Clear description of the problem, bug, or challenge encountered]

### Impact
- **Severity**: [CRITICAL|HIGH|MEDIUM|LOW]
- **Affected Components**: [List components/modules affected]
- **User Impact**: [How this affects users/functionality]

### Discovery Context
- **When**: [When was this discovered? During which phase?]
- **Where**: [In which file/module/test?]
- **Trigger**: [What action/condition triggered the issue?]

---

## Root Cause Analysis

### Investigation Steps
1. [Step 1: What was checked]
   - Result: [Finding]
2. [Step 2: What was checked]
   - Result: [Finding]
3. [Step 3: What was checked]
   - Result: [Finding]

### Root Cause
[Detailed explanation of WHY the problem occurred]

**Evidence**:
```[language]
[Code/logs/output showing the root cause]
```

### Contributing Factors
- **Factor 1**: [Description]
- **Factor 2**: [Description]
- **Factor 3**: [Description]

---

## Attempted Solutions

### Solution Attempt #1
**Approach**: [What was tried]  
**Result**: [FAILED|PARTIAL|SUCCESS]  
**Reason**: [Why it didn't work or only partially worked]

```[language]
[Code or commands used]
```

### Solution Attempt #2
**Approach**: [What was tried]  
**Result**: [FAILED|PARTIAL|SUCCESS]  
**Reason**: [Why it didn't work or only partially worked]

```[language]
[Code or commands used]
```

### Solution Attempt #3
**Approach**: [What was tried]  
**Result**: [FAILED|PARTIAL|SUCCESS]  
**Reason**: [Why it didn't work or only partially worked]

```[language]
[Code or commands used]
```

---

## Final Solution

### Approach
[Describe the solution that actually worked]

### Implementation
```[language]
[Final code/configuration that resolved the issue]
```

### Verification
```powershell
# Test 1: Verify fix works
PS> [Command]
✅ [Result]

# Test 2: Verify no regression
PS> [Command]
✅ [Result]
```

### Why This Works
[Explain WHY this solution resolves the root cause]

---

## Prevention Measures

### Immediate Actions
- [ ] [Action to prevent recurrence]
- [ ] [Documentation update needed]
- [ ] [Test coverage added]

### Long-term Improvements
- [ ] [Architectural change to prevent similar issues]
- [ ] [Process improvement]
- [ ] [Tool/automation to catch this earlier]

---

## Related Issues

### Similar Past Issues
- **[Issue/Task #X]**: [Brief description and how it relates]
- **[Issue/Task #Y]**: [Brief description and how it relates]

### Potential Future Issues
- **[Potential Issue 1]**: [Description and mitigation]
- **[Potential Issue 2]**: [Description and mitigation]

---

## Lessons Learned

### Technical Insights
1. **[Insight 1]**: [What was learned about the system]
2. **[Insight 2]**: [What was learned about the technology]
3. **[Insight 3]**: [What was learned about the problem domain]

### Process Insights
1. **[Insight 1]**: [What was learned about development process]
2. **[Insight 2]**: [What was learned about testing approach]

### Best Practices
- [Practice 1]: [Description]
- [Practice 2]: [Description]

---

## Timeline

| Time    | Event                    | Duration |
| ------- | ------------------------ | -------- |
| [HH:MM] | [Issue discovered]       | -        |
| [HH:MM] | [Investigation started]  | [X min]  |
| [HH:MM] | [Root cause identified]  | [X min]  |
| [HH:MM] | [Solution implemented]   | [X min]  |
| [HH:MM] | [Verification completed] | [X min]  |

**Total Time**: [X hours/minutes from discovery to resolution]

---

## References

### Documentation
- [Link to relevant docs]
- [Link to API reference]
- [Link to related guides]

### Code References
- [Link to specific file/line causing issue]
- [Link to fix implementation]
- [Link to related test]

### External Resources
- [Stack Overflow / GitHub issue link]
- [Documentation / article link]
- [Related research / blog post]

---

## Appendix

### Full Error Logs
```
[Complete error logs if relevant]
```

### Environment Details
- **OS**: [Operating system]
- **Python Version**: [X.X.X]
- **Dependencies**: [Relevant package versions]
- **Configuration**: [Relevant config settings]

### Screenshots (if applicable)
[Descriptions or links to screenshots]

---

## Usage Instructions

1. **Create this document** when encountering a significant issue during task implementation
2. **Document as you investigate** - don't wait until after resolution
3. **Be thorough**: Future you (or others) will thank you
4. **Include evidence**: Logs, outputs, screenshots
5. **Share knowledge**: These diagnoses help prevent future issues

## Tips for Writing Good Diagnosis Reports

- **Start immediately**: Document while investigating, not after
- **Include failed attempts**: They're valuable learning
- **Be specific**: "Error in parser" is too vague
- **Show your work**: Include commands, outputs, observations
- **Think prevention**: How can this be caught earlier next time?
- **Link related issues**: Build knowledge graph of similar problems

## Template Version
Version: 1.0  
Last Updated: 2026-01-04  
For use with: DoR/DoD methodology, debugging, and troubleshooting
