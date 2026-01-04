# Three-Tier Documentation Hierarchy

**A universal documentation methodology for software projects: PRD → TASK → Code**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://github.com/ozand/three-tier-docs/releases)

---

## What is This?

A **production-tested documentation system** that bridges the gap between planning and implementation. Originally developed for [redis_wrapper](https://github.com/ozand/redis_wrapper), now available as a standalone methodology for any project.

### The Problem

- 📝 Documentation scattered across project root
- 🤔 No clear planning process for complex features
- 🔀 Dependencies between tasks unclear
- ❌ Architecture decisions undocumented
- 🔄 Planning-to-implementation disconnect

### The Solution

Three documentation tiers that work together:

```
📋 Tier 1: PRD (Product Requirements Document)
    ↓ Strategic planning, dependency mapping, phases
    
📊 Tier 2: TASK (Definition of Ready/Done)
    ↓ Tactical execution, test-driven development
    
💻 Tier 3: Code + Documentation
    ↓ Implementation with user guides
```

---

## Quick Start

### 1. Clone into Your Project

```bash
# As a subdirectory (recommended for single project)
cd your-project
git clone https://github.com/ozand/three-tier-docs.git .three-tier-docs

# Or as a submodule (recommended for updates)
git submodule add https://github.com/ozand/three-tier-docs.git .three-tier-docs
```

### 2. Export Templates

**PowerShell**:
```powershell
.\.three-tier-docs\scripts\export.ps1 -NewProjectPath "." -ProjectName "YourProject"
```

**Bash**:
```bash
./.three-tier-docs/scripts/export.sh . "YourProject"
```

### 3. Customize

Edit `.github/copilot-instructions.md` - replace all `[REPLACE THIS SECTION]` markers with your project specifics:

- Project architecture and tech stack
- Error handling patterns
- Testing conventions
- Developer workflows

**See**: `CUSTOMIZE_METHODOLOGY.md` (auto-generated during export)

### 4. Start Using

**For complex features** (3+ interdependent tasks):
```bash
cp docs/templates/PRD_FEATURE_TEMPLATE.md docs/prd/features/my_feature.md
# Fill in sections, break down into TASKs
```

**For simple work units**:
```bash
cp docs/templates/TASK_DoR_TEMPLATE.md docs/reports/TASK1_DoR.md
# Implement, then create DoD
cp docs/templates/TASK_DoD_TEMPLATE.md docs/reports/TASK1_DoD.md
```

---

## What's Included

### Templates (7)

| Template                             | Purpose                                                       | Size    |
| ------------------------------------ | ------------------------------------------------------------- | ------- |
| **PRD_FEATURE_TEMPLATE.md**          | Single feature planning with functional decomposition         | ~60 KB  |
| **PRD_PROJECT_TEMPLATE.md**          | Complex projects using RPG method (Repository Planning Graph) | ~120 KB |
| **ADR_TEMPLATE.md**                  | Architecture Decision Records (Michael Nygard pattern)        | ~40 KB  |
| **TASK_DoR_TEMPLATE.md**             | Definition of Ready (before starting work)                    | ~18 KB  |
| **TASK_DoD_TEMPLATE.md**             | Definition of Done (verification & metrics)                   | ~27 KB  |
| **TASK_DIAGNOSIS_TEMPLATE.md**       | Problem diagnosis and root cause analysis                     | ~22 KB  |
| **copilot-instructions_TEMPLATE.md** | AI agent instructions (GitHub Copilot, Claude, etc.)          | ~64 KB  |

### Documentation

- **[docs/EXPORT_GUIDE.md](docs/EXPORT_GUIDE.md)** - Complete export and setup instructions
- **[docs/CUSTOMIZATION_GUIDE.md](docs/CUSTOMIZATION_GUIDE.md)** - How to adapt to your project
- **[docs/EXAMPLES.md](docs/EXAMPLES.md)** - Adaptation examples (React, Go, Python)
- **[docs/prd/README.md](docs/prd/README.md)** - PRD workflow and decision trees

### Scripts

- **scripts/export.ps1** - PowerShell export script
- **scripts/export.sh** - Bash export script
- **scripts/sync.ps1** - Sync improvements from this repo to your project

---

## When to Use

### ✅ Good Fit For

**Project Types**:
- Complex backend services (microservices, APIs)
- Full-stack applications with multiple modules
- Infrastructure/DevOps projects
- Developer tools and libraries

**Team Characteristics**:
- 3+ developers (distributed or co-located)
- Need clear planning before coding
- Junior developers (structure helps)
- Long-term projects (6+ months)

**Problem Domains**:
- Complex dependencies between features
- Architectural decisions need documentation
- Performance/scale considerations
- Regulatory/compliance requirements

### ❌ Not Recommended For

- Simple scripts or utilities
- One-time data migrations
- Exploratory prototypes (unknown requirements)
- Solo developer on small project (<1 month)

---

## Examples

### Example 1: React/Next.js Frontend

```markdown
## Project Overview
Next.js 14 app with TypeScript, Server Components, Tailwind CSS.

## Architecture
- Pages/App Router: File-based routing with RSC
- Components: Reusable UI in components/
- API: Route handlers in app/api/
- State: React Query + Zustand
```

**PRD Example**: Infinite Scroll Product List (feature PRD)

---

### Example 2: Go Microservice

```markdown
## Project Overview
Go microservice with gRPC API, PostgreSQL, Redis caching.

## Architecture
- API Layer: gRPC service definitions in proto/
- Service Layer: Business logic in internal/service/
- Repository: Database access in internal/repo/
```

**PRD Example**: Rate Limiting with Token Bucket (feature PRD)

---

### Example 3: Python ML Pipeline

```markdown
## Project Overview
ML pipeline with scikit-learn, feature engineering, FastAPI serving.

## Architecture
- Data Layer: ETL pipelines in data/
- Feature Layer: Engineering in features/
- Model Layer: Training in models/
- Serving: FastAPI endpoints in api/
```

**PRD Example**: Automated Feature Selection Pipeline (project PRD with RPG)

**See**: [docs/EXAMPLES.md](docs/EXAMPLES.md) for complete examples

---

## Workflow

### The Three-Tier Flow

```
┌─────────────────────────────────────────────────────────────┐
│ TIER 1: PRD (Planning)                                      │
├─────────────────────────────────────────────────────────────┤
│ • Define problem and success metrics                        │
│ • Functional decomposition (capabilities → features)        │
│ • Structural decomposition (modules, integration points)    │
│ • Dependency chain (topological ordering)                   │
│ • Implementation roadmap (phases with entry/exit criteria)  │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ TIER 2: TASK (Execution)                                    │
├─────────────────────────────────────────────────────────────┤
│ DoR: Acceptance criteria, constraints, test plan            │
│ Implementation: Test-driven development                      │
│ DoD: Verification evidence, metrics, lessons learned        │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ TIER 3: Code + Docs (Implementation)                        │
├─────────────────────────────────────────────────────────────┤
│ • Working code with tests                                   │
│ • User guides (if behavior changed)                         │
│ • API documentation (if endpoints added)                    │
│ • Update PRD with actual outcomes                           │
└─────────────────────────────────────────────────────────────┘
```

### Decision Tree

**When to create a PRD?**
- ✅ Feature requires 3+ interdependent TASKs
- ✅ Complex dependencies across multiple modules
- ✅ Architectural decision affects multiple systems
- ✅ Need to plan implementation phases

**When to create a TASK directly?**
- ✅ Single, well-defined unit of work
- ✅ Bug fix or small enhancement
- ✅ No complex dependencies
- ✅ Implementation is clear

**When to create an ADR?**
- ✅ Significant architectural choice
- ✅ Multiple viable options exist
- ✅ Decision has long-term implications
- ✅ Need to document trade-offs

---

## Syncing Improvements

This repository evolves as teams improve the methodology. Stay updated:

### Initial Setup (One-time)

```bash
# Add as git submodule
git submodule add https://github.com/ozand/three-tier-docs.git .three-tier-docs
git commit -m "Add three-tier-docs methodology"
```

### Pull Latest Updates

```bash
# Update to latest version
cd .three-tier-docs
git pull origin main

# Review changes
git diff HEAD~1

# Merge relevant changes into your project
# (templates, improved workflows, etc.)
```

### Use Sync Script

```powershell
# PowerShell
.\.three-tier-docs\scripts\sync.ps1

# Reviews changes and prompts for what to update
```

### Contributing Back

Found an improvement? Share it!

```bash
cd .three-tier-docs
git checkout -b feature/improved-prd-template
# Make changes
git commit -m "feat: Add risk matrix section to PRD template"
git push origin feature/improved-prd-template
# Open PR on GitHub
```

---

## Features

### RPG Method (Repository Planning Graph)

From Microsoft Research - for complex projects with many dependencies:

1. **Functional Decomposition**: Capabilities → Features → Modules
2. **Explicit Dependencies**: Every feature lists what it depends on
3. **Topological Ordering**: Level 0 (no deps) → Level N
4. **Structural Mapping**: Features map to specific files/modules

**Example**:
```
Capability: Observability Stack
├── Level 0 (Foundation)
│   ├── F1.1: Prometheus endpoint
│   ├── F2.1: OpenTelemetry integration
│   └── F3.1: JSON log format
├── Level 1 (Depends on Level 0)
│   ├── F1.2: Custom metrics (requires F1.1)
│   └── F2.2: Span instrumentation (requires F2.1)
└── Level 2 (Depends on Level 1)
    ├── F1.3: Metrics aggregation (requires F1.2)
    └── F2.3: Trace propagation (requires F2.1, F2.2)
```

### ADR Pattern (Architecture Decision Records)

Based on Michael Nygard's pattern:

- **Context**: Forces at play (technical, political, project)
- **Decision**: What we decided (clear statement)
- **Considered Options**: Alternatives with pros/cons/effort
- **Rationale**: Why this option is best
- **Consequences**: Positive/negative/neutral implications

### DoR/DoD (Definition of Ready/Done)

**DoR** (before starting):
- Goal and scope
- Acceptance criteria
- Constraints and assumptions
- Test plan
- Dependencies

**DoD** (after completion):
- AC verification (with commands/evidence)
- Files created/modified
- Test results
- Metrics (time, LOC, complexity)
- Lessons learned

---

## Success Stories

### redis_wrapper Project

**Before Three-Tier Methodology**:
- ❌ 32 MD files cluttering project root
- ❌ No clear feature planning process
- ❌ TASK docs incomplete or missing
- ❌ Difficulty tracking dependencies

**After Three-Tier Methodology**:
- ✅ Organized documentation (90% reduction in root files)
- ✅ Clear PRD → TASK → Code workflow
- ✅ Example PRD shows all phases upfront
- ✅ Templates ensure consistency

**Key Metrics**:
- File organization: 32 → 3 MD files in root
- Planning clarity: Dependencies explicit in PRD
- Time savings: ~20% less "what to build next" discussions
- Knowledge retention: Faster onboarding (2 days → 1 day)

---

## Customization Strategies

### Option A: Minimal (30 minutes)

**For**: Small projects, personal projects, prototypes

1. Copy templates
2. Update project name in copilot-instructions.md
3. Add 1-2 paragraphs about architecture
4. Start using workflow

**Result**: Basic methodology, grow organically

---

### Option B: Full (4-6 hours)

**For**: Team projects, production systems

1. Copy templates
2. Write comprehensive project sections:
   - Architecture with diagrams
   - Error handling (exception hierarchy)
   - Testing conventions
   - Developer workflows
   - Project patterns
3. Create 1-2 example PRDs
4. Document team conventions
5. Add CI/CD integration

**Result**: Fully tailored methodology

---

## Documentation

| Document                                                  | Description                                      |
| --------------------------------------------------------- | ------------------------------------------------ |
| **[EXPORT_GUIDE.md](docs/EXPORT_GUIDE.md)**               | Complete export instructions (Bash + PowerShell) |
| **[CUSTOMIZATION_GUIDE.md](docs/CUSTOMIZATION_GUIDE.md)** | Customization strategies and tips                |
| **[EXAMPLES.md](docs/EXAMPLES.md)**                       | Adaptation examples (React, Go, Python)          |
| **[docs/prd/README.md](docs/prd/README.md)**              | PRD workflow and decision trees                  |

---

## FAQ

**Q: Do I need all three tiers?**  
A: No. Start with TASK tier (DoR/DoD), add PRD as complexity grows. ADRs optional but recommended.

**Q: Can I use templates without copilot-instructions.md?**  
A: Yes! Templates work standalone. copilot-instructions.md is for AI agents (optional).

**Q: What if my project doesn't fit the pattern?**  
A: Adapt freely! Core concepts (planning → execution → docs) are universal. Change structure to fit.

**Q: How do I convince my team?**  
A: Start small. Use DoR/DoD for one feature, show time savings, gradually add PRDs.

**Q: Can I simplify templates?**  
A: Absolutely! Templates show all possibilities. Remove sections you don't need.

---

## Contributing

We welcome improvements!

1. Fork the repository
2. Create feature branch (`git checkout -b feature/improved-template`)
3. Make changes with clear commit messages
4. Submit PR with description of improvement

**Ideas for contributions**:
- Additional template sections
- New example adaptations
- Improved automation scripts
- Better documentation
- Bug fixes

---

## License

MIT License - use freely in your projects!

See [LICENSE](LICENSE) for details.

---

## Credits

**Developed by**: [ozand](https://github.com/ozand)  
**Original Project**: [redis_wrapper](https://github.com/ozand/redis_wrapper)  
**Based on**:
- RPG Method (Microsoft Research)
- ADR Pattern (Michael Nygard)
- DoR/DoD Best Practices

---

## Support

- **Issues**: [GitHub Issues](https://github.com/ozand/three-tier-docs/issues)
- **Discussions**: [GitHub Discussions](https://github.com/ozand/three-tier-docs/discussions)
- **Source Project**: [redis_wrapper](https://github.com/ozand/redis_wrapper)

---

## Changelog

### v1.0.0 (2026-01-04)

🎉 Initial release

- ✅ 7 comprehensive templates (PRD, TASK, ADR)
- ✅ Export scripts (PowerShell + Bash)
- ✅ Complete documentation
- ✅ 3 example adaptations
- ✅ Sync workflow for updates

---

**Star ⭐ this repo if you find it useful!**
