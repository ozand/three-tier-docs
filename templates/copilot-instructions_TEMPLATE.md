# Copilot Instructions for [PROJECT_NAME]

## Project Overview

**[REPLACE THIS SECTION]**

[Describe your project in 2-3 paragraphs:
- What does it do? (Purpose and functionality)
- What technology stack? (Languages, frameworks, key dependencies)
- What architectural patterns? (Layered, microservices, event-driven, etc.)
- What are the key components? (API, database, background jobs, etc.)]

**Example**:
> This is a FastAPI-based REST API that integrates with Redis for caching and A-Parser for web scraping. The architecture follows a three-layer design: API routes handle HTTP requests, service layer contains business logic, and core layer provides configuration and error handling. The project uses a registry-based pattern where all parser configurations are defined in YAML, not hardcoded.

---

## File Organization (CRITICAL)

**⚠️ NEVER create documentation files in project root. Always use appropriate subdirectories.**

### Documentation Structure
```
docs/
├── prd/                  # Product Requirements Documents
│   ├── features/        # Feature PRDs (single features)
│   ├── projects/        # Project PRDs (complex multi-feature)
│   └── architecture/    # Architecture Decision Records (ADRs)
│
├── reports/             # Task documentation (TASK*_DoR.md, TASK*_DoD.md, TASK*_DIAGNOSIS.md)
├── guides/              # User-facing guides and tutorials
├── deployment/          # Deployment documentation and checklists
├── architecture/        # Architecture decisions and design docs
├── integration/         # Integration guides (external services)
├── testing/             # Testing documentation and reports
└── templates/           # Document templates (PRD, TASK, ADR)

journals/                # Daily development session logs only
scripts/                 # All scripts (deployment, testing, utilities)
```

### Critical Rules
- ❌ **NEVER** create `TASK*` files in project root
- ✅ **ALWAYS** use `docs/reports/TASKN_DoR.md`, `docs/reports/TASKN_DoD.md`, `docs/reports/TASKN_DIAGNOSIS.md`
- ✅ Guides and tutorials → `docs/guides/`
- ✅ Deployment docs → `docs/deployment/`
- ✅ Daily logs only → `journals/YYYY_MM_DD.md`

---

## Architecture: The Big Picture

**[REPLACE THIS SECTION]**

[Explain your architecture in detail:
- How is the codebase organized? (Directory structure, module boundaries)
- What are the main layers/components? (With responsibilities)
- How do they interact? (Data flow, dependencies)
- What patterns do you use? (Singleton, Factory, Dependency Injection, etc.)]

**Example Structure**:
```
### Three-Layer Design
1. **API Layer** (`app/api/routes_*.py`): HTTP endpoints with auth, validation
2. **Service Layer** (`app/services/`): Business logic with stateful services
3. **Core Layer** (`app/core/`): Config, errors, logging

### Critical Architectural Decisions
[Describe key patterns unique to your project]
- **Pattern Name**: Brief explanation of what it is and why
- **Integration Points**: How external services connect
- **Authentication Chain**: How auth works end-to-end
```

---

## Documentation Hierarchy: PRD → TASK → Code (Critical Pattern)

This project uses a three-tier documentation system for development:

### Tier 1: PRD (Product Requirements Document) - Planning Layer
**Purpose**: Strategic planning, feature scoping, dependency mapping  
**When to use**: Complex features, multi-step projects, architectural changes  
**Location**: `docs/prd/`

**Types**:
- **Feature PRD** (`docs/prd/features/*.md`): Single features with functional decomposition
  - Template: `docs/templates/PRD_FEATURE_TEMPLATE.md`
  - Example: User authentication, caching layer, API rate limiting
- **Project PRD** (`docs/prd/projects/*.md`): Complex projects using RPG method (Repository Planning Graph)
  - Template: `docs/templates/PRD_PROJECT_TEMPLATE.md`
  - Example: Observability stack, multi-tenant architecture
- **ADR** (`docs/prd/architecture/ADR-NNNN-*.md`): Architecture Decision Records
  - Template: `docs/templates/ADR_TEMPLATE.md`
  - Example: Database choice, authentication strategy, deployment model

**PRD Workflow**:
1. Create PRD with problem statement, capabilities, dependencies, phases
2. Break down PRD into TASKs (one TASK per atomic unit of work)
3. Link TASKs back to PRD in both DoR and PRD itself
4. After implementation, update PRD with actual outcomes

### Tier 2: TASK (Definition of Ready/Done) - Execution Layer
**Purpose**: Tactical execution, test-driven development, verification  
**When to use**: Every unit of work (can exist standalone or from PRD breakdown)  
**Location**: `docs/reports/`

**Process**:
1. **Before starting**: Create `docs/reports/TASKN_DoR.md` with acceptance criteria, constraints, test plan
   - **Use template**: Copy from `docs/templates/TASK_DoR_TEMPLATE.md`
   - **Link to PRD**: If TASK comes from PRD, reference it in "Related Documents" section
2. **Implementation**: Follow test-driven approach (see examples in `tests/`)
3. **Completion**: Create `docs/reports/TASKN_DoD.md` + `docs/reports/TASKN_DIAGNOSIS.md` with verification evidence
   - **Use templates**: Copy from `docs/templates/TASK_DoD_TEMPLATE.md` and `TASK_DIAGNOSIS_TEMPLATE.md`
4. **Tests**: Run tests according to your project's conventions

**Example Pattern**:
- Each AC (Acceptance Criteria) has verification section with specific commands
- Tests must be runnable independently
- Git commits reference issues: `"fix: Implement Issue #1 - Feature Name"`
- **IMPORTANT**: All TASK* documentation goes in `docs/reports/`, never in project root

### Tier 3: Code + Documentation - Implementation Layer
**Purpose**: Actual code, user guides, API docs  
**When to use**: Always (code is the ultimate truth)  
**Locations**: `[your_source_directory]/`, `docs/guides/`, `docs/api/`

**Sync Requirements**:
- After TASK completion: Update user guides if behavior changed
- After PRD completion: Create/update guide in `docs/guides/` explaining feature
- Keep API docs current with code changes

### Decision Tree: PRD vs TASK

**Use PRD when**:
- Feature requires 3+ interdependent TASKs
- Need to map dependencies across multiple modules
- Architectural decision affects multiple systems
- Planning complex project (observability, multi-tenancy, etc.)

**Use TASK directly when**:
- Single, well-defined unit of work
- Bug fix or small enhancement
- No complex dependencies
- Implementation is clear

**Use ADR when**:
- Making significant architectural choice
- Multiple viable options exist
- Decision has long-term implications
- Need to document trade-offs

**Quick Reference**: See `docs/prd/README.md` for complete PRD workflow, `docs/guides/FILE_ORGANIZATION_GUIDE.md` for file placement

---

## Error Handling System

**[REPLACE THIS SECTION]**

[Define your error handling approach:
- Custom exception hierarchy (if any)
- Error response format (JSON, status codes, etc.)
- Logging strategy (what to log, log levels)
- Error recovery patterns]

**Example**:
```python
# Custom Exception Hierarchy
class AppError(Exception):
    """Base exception for all application errors."""
    def __init__(self, message: str, code: str, status_code: int):
        self.message = message
        self.code = code
        self.status_code = status_code

class ValidationError(AppError):
    """Raised when input validation fails."""
    pass

class NotFoundError(AppError):
    """Raised when resource is not found."""
    pass

# Error Response Pattern
# Every error includes: request_id, timestamp, code, message, details
# Production: safe messages only
# Development: add debug info (traceback, type, path)
```

**Always use custom exceptions, never generic exceptions**:
```python
# ❌ Wrong
raise Exception("Not found")

# ✅ Correct
raise NotFoundError(resource="User", id=user_id)
```

---

## Testing Conventions

**[REPLACE THIS SECTION]**

[Define your testing approach:
- How to run tests (commands)
- Test structure (unit, integration, E2E)
- Test file naming and location
- Fixtures and test data
- Coverage requirements]

**Example**:
```bash
# Unit tests
pytest tests/unit/

# Integration tests
pytest tests/integration/

# E2E tests
pytest tests/e2e/

# Run all tests with coverage
pytest --cov=app tests/
```

### Test Structure
```
tests/
├── unit/           # Fast, isolated unit tests
├── integration/    # Tests with external dependencies (DB, API)
└── e2e/            # Full workflow tests
```

---

## Critical Developer Workflows

**[REPLACE THIS SECTION]**

[Document common developer tasks:
- How to set up development environment
- How to run the application locally
- How to build and deploy
- How to debug issues
- Common troubleshooting steps]

**Example**:
```bash
# Setup
python -m venv venv
source venv/bin/activate  # or venv\Scripts\activate on Windows
pip install -r requirements.txt

# Run locally
python -m app.main  # or uvicorn app.main:app --reload

# Run tests
pytest tests/

# Build
docker build -t myapp:latest .

# Deploy
./scripts/deploy.sh production
```

---

## Project-Specific Conventions

**[REPLACE THIS SECTION]**

[Document conventions specific to your project:
- File/directory naming patterns
- Import conventions
- Code style (if beyond linter)
- Configuration management
- Environment variables]

**Example**:
### File Organization
- `app/api/routes_*.py`: One file per endpoint group
- `app/services/`: Stateful services (singletons, caches)
- `app/models/`: Data models (Pydantic, ORM, etc.)

### Naming Patterns
- Custom exceptions: `*Error` suffix
- Service singletons: Use `get_*()` factory functions
- Async functions: All I/O operations must be async

### Import Conventions
```python
# Always use absolute imports
from app.core.config import get_settings  # ✅
from ..core.config import get_settings    # ❌
```

### Configuration Access
```python
from app.core.config import settings

# Access settings
db_url = settings.database_url
debug_mode = settings.debug
```

---

## Critical Integration Points

**[REPLACE THIS SECTION]**

[Document how your project integrates with external systems:
- External APIs and their authentication
- Databases and connection patterns
- Message queues or event buses
- Cache systems
- Third-party services]

**Example**:
### Database Integration
- PostgreSQL for persistent data
- Connection pool: SQLAlchemy with asyncpg
- Migrations: Alembic

### Cache Integration
- Redis for session storage and API caching
- Keys pattern: `{namespace}:{resource}:{id}`
- TTL strategy: Sessions 1h, API responses 5m

### External API Integration
- Auth: OAuth2 with refresh tokens
- Rate limiting: Exponential backoff
- Error handling: Retry 3 times with jitter

---

## Journal Workflow

### Purpose
`journals/` directory tracks daily development sessions with DoR/DoD methodology:
- **Session logs**: What was accomplished, time spent, decisions made
- **Task tracking**: Links to `docs/reports/TASK*_DoR/DoD/DIAGNOSIS` files
- **Learning notes**: Insights, patterns discovered, pitfalls avoided
- **Note**: Only journal files belong in `journals/`, all TASK* docs go in `docs/reports/`

### Naming Convention
```
journals/YYYY_MM_DD.md
Example: journals/2026_01_04.md
```

### Journal Structure Pattern
```markdown
# Development Journal - Month Day, Year

## Session Overview
Brief summary of what was accomplished

## Tasks Completed

### ✅ Task #N: Task Title (Priority)
**Time**: HH:MM - HH:MM (X hours)
**Status**: COMPLETED ✅

#### Implementation Summary
- What was built
- Key features
- Technical decisions

#### Results
- **Commit**: hash
- **Tests**: X/X passing ✅
- **Issue**: Closed on GitHub
- **Files Modified**: N files, X insertions(+), Y deletions(-)

#### Lessons Learned
- What worked well
- What to improve
- Patterns to follow

---

## Total Session Metrics
- **Issues Closed**: N
- **Tests Created**: N (all passing)
- **Lines Added**: ~N
- **Time**: N hours
```

### When to Update Journal
- **Start of session**: Create new journal file or continue existing
- **After each task**: Document completion with metrics
- **End of session**: Add summary with total metrics
- **Key decisions**: Document architectural choices and their rationale

---

## Security Critical

**[REPLACE THIS SECTION]**

[Document security considerations:
- Authentication/authorization approach
- Secrets management (API keys, tokens)
- Data encryption (at rest, in transit)
- Security best practices for your stack]

**Example**:
- **Never enable DEBUG mode in production** - exposes stack traces
- **API Keys**: Store in environment variables, never in code
- **Passwords**: Hash with bcrypt (cost factor 12)
- **HTTPS**: Required for all production endpoints

---

## Common Pitfalls

**[REPLACE THIS SECTION]**

[Document common mistakes developers make in your project:
- Anti-patterns to avoid
- Easy-to-miss configuration issues
- Performance gotchas
- Debugging tips]

**Example**:
1. **Don't hardcode configuration** - use environment variables or config files
2. **Don't use generic exceptions** - use custom error types for clarity
3. **Don't forget request IDs** - all errors should include UUID for tracking
4. **Don't skip tests** - tests must pass before merge

---

## Quick Reference Files

**[REPLACE THIS SECTION]**

[List key documentation files for quick reference:
- Architecture overview
- API documentation location
- Common workflows guide
- Recent work examples (journals)]

**Example**:
- **Architecture**: `README.md` (overview), `docs/architecture/SYSTEM_DESIGN.md`
- **API docs**: Auto-generated at `/docs` (Swagger UI) or `docs/api/API_REFERENCE.md`
- **Testing**: `docs/testing/TESTING.md`
- **Recent work**: `journals/YYYY_MM_DD.md`
- **Task reports**: `docs/reports/TASK*`

---

## When in Doubt

**[REPLACE THIS SECTION]**

[Provide quick decision-making guides:
- Where to find specific information
- Who to ask for help
- How to verify changes are correct
- Common debugging steps]

**Example**:
1. Check `README.md` for project overview and setup
2. See `docs/guides/` for feature-specific documentation
3. Follow patterns from recent completed TASKs (`docs/reports/TASK*_DoD.md`)
4. Run tests to verify changes: `pytest tests/`
5. Check health endpoint: `curl http://localhost:8000/health`

---

## Customization Notes

**This is a generic template.** You MUST customize:

1. **Project Overview**: Replace with your project's description
2. **Architecture**: Replace with your system design
3. **Error Handling**: Define your exception hierarchy
4. **Testing**: Document your test setup and conventions
5. **Workflows**: Document your dev/build/deploy processes
6. **Integrations**: Document your external dependencies
7. **Security**: Document your security requirements
8. **Pitfalls**: Add common mistakes specific to your project
9. **Quick Reference**: Link to your key documentation

**Remove placeholders** marked with `[REPLACE THIS SECTION]` after customization.

---

**Template Version**: 1.0  
**Last Updated**: 2026-01-04  
**Based on**: redis_wrapper Three-Tier Documentation Hierarchy  
**Source**: https://github.com/ozand/redis_wrapper
