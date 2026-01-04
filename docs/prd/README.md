# PRD Documentation

This directory contains Product Requirements Documents (PRDs) and Architecture Decision Records (ADRs) for redis_wrapper project.

## Directory Structure

```
prd/
├── features/         # Feature-level PRDs (single capability or enhancement)
├── projects/         # Project-level PRDs (major initiatives with multiple features)
└── architecture/     # Architecture Decision Records (ADRs)
```

## When to Use Each Type

### Feature PRD (`features/`)
**Use when**:
- Adding a new feature or capability
- Feature requires ≥3 tasks
- Feature has dependencies on other modules
- Need to plan implementation phases

**Template**: `docs/templates/PRD_FEATURE_TEMPLATE.md`

**Examples**:
- Namespace isolation for multi-tenant support
- Rate limiting per parser type
- Advanced caching strategy
- New authentication method

### Project PRD (`projects/`)
**Use when**:
- Building a new major system or module
- Project spans multiple features
- Complex dependency chains across modules
- Requires architectural planning

**Template**: `docs/templates/PRD_PROJECT_TEMPLATE.md` (RPG method)

**Examples**:
- Complete MCP server rewrite
- Multi-database support (Redis + PostgreSQL)
- Distributed parser execution
- GraphQL API layer

### Architecture Decision Record (`architecture/`)
**Use when**:
- Making significant architectural decisions
- Choosing between technology alternatives
- Documenting trade-offs and rationale
- Need to explain "why" for future developers

**Template**: `docs/templates/ADR_TEMPLATE.md`

**Examples**:
- Why we chose FastAPI over Flask
- Parser registry pattern vs individual parser services
- Redis as primary datastore vs PostgreSQL
- JWT auth vs session-based auth

## PRD → TASK Workflow

### Full Workflow (With PRD)

```
1. PLANNING PHASE
   ├─ Create PRD in appropriate directory
   ├─ Define functional decomposition
   ├─ Map to structural components
   ├─ Identify dependencies
   └─ Plan implementation phases
   
2. TASK BREAKDOWN
   ├─ PRD identifies tasks from roadmap
   ├─ Create TASKN_DoR.md for each task
   └─ Reference PRD in DoR
   
3. IMPLEMENTATION
   ├─ Follow DoR acceptance criteria
   ├─ TDD: RED → GREEN → REFACTOR
   └─ Create TASKN_DoD.md with evidence
   
4. DOCUMENTATION UPDATE
   ├─ Add "Implementation Notes" to PRD
   ├─ Create ADR if architecture changed
   └─ Update relevant guides
```

### Simplified Workflow (Without PRD)

```
1. TASK CREATION
   └─ Create TASKN_DoR.md directly
   
2. IMPLEMENTATION
   └─ Follow DoR → DoD cycle
   
3. DOCUMENTATION UPDATE
   └─ Update relevant docs if needed
```

## Decision Tree: PRD or TASK?

```
Start
  │
  ├─ Is this a new module/system?
  │  └─ YES → Project PRD (RPG method)
  │
  ├─ Does feature require ≥3 tasks?
  │  └─ YES → Feature PRD
  │
  ├─ Are there complex dependencies?
  │  └─ YES → Feature/Project PRD
  │
  ├─ Is this an architectural change?
  │  └─ YES → Feature PRD + ADR
  │
  ├─ Is this a simple task/bug fix?
  │  └─ YES → TASK (DoR/DoD) directly
  │
  └─ When in doubt → Feature PRD (can always simplify later)
```

## Naming Conventions

### Feature PRDs
**Pattern**: `feature_name.md` or `feature_category_name.md`

**Examples**:
- `namespace_isolation.md`
- `rate_limiting_per_parser.md`
- `advanced_caching.md`
- `oauth2_authentication.md`

### Project PRDs
**Pattern**: `project_name.md` or `initiative_name.md`

**Examples**:
- `mcp_server_v2.md`
- `multi_database_support.md`
- `distributed_parsing.md`
- `graphql_api.md`

### ADRs
**Pattern**: `ADR-NNNN-decision-title.md` (numbered sequentially)

**Examples**:
- `ADR-0001-fastapi-framework.md`
- `ADR-0002-parser-registry-pattern.md`
- `ADR-0003-redis-primary-datastore.md`
- `ADR-0004-jwt-authentication.md`

## Integration with Existing Docs

### Hierarchy

```
README.md (Project Overview)
    │
    ├─── docs/prd/           (Planning & Architecture)
    │    ├─ features/        (What we're building)
    │    ├─ projects/        (Major initiatives)
    │    └─ architecture/    (Why & how decisions)
    │
    ├─── docs/reports/       (Execution)
    │    └─ TASK*_DoR/DoD    (Implementation tracking)
    │
    ├─── docs/guides/        (User Documentation)
    │    └─ How-to guides    (Using the system)
    │
    └─── docs/architecture/  (System Design)
         └─ Design docs      (Current architecture)
```

### Cross-References

**From PRD to TASK**:
```markdown
## Implementation
See [TASK7_DoR.md](../reports/TASK7_DoR.md) for namespace isolation implementation.
```

**From TASK to PRD**:
```markdown
## Context
This task implements namespace isolation as defined in 
[namespace_isolation.md](../prd/features/namespace_isolation.md).
```

**From ADR to PRD**:
```markdown
## Related PRDs
- [mcp_server_v2.md](../projects/mcp_server_v2.md) - Implements this decision
```

## Templates

All PRD templates are located in `docs/templates/`:

1. **PRD_FEATURE_TEMPLATE.md** - For single features/enhancements
2. **PRD_PROJECT_TEMPLATE.md** - For major projects with RPG method
3. **ADR_TEMPLATE.md** - For architecture decisions

## Best Practices

### Writing PRDs

1. **Start with the problem**, not the solution
2. **Define success metrics** - make outcomes measurable
3. **Map capabilities to structure** - don't jump to code organization
4. **Make dependencies explicit** - never assume
5. **Keep it living** - update post-implementation

### Maintaining PRDs

1. **Add "Implementation Notes"** after feature is complete
2. **Link to related TASKs** for traceability
3. **Update if architecture changed** during implementation
4. **Archive obsolete PRDs** in `docs/archive/` (don't delete)

### Creating ADRs

1. **One decision per ADR** - keep focused
2. **Document context and alternatives** - explain why
3. **Include trade-offs** - nothing is perfect
4. **Date decisions** - context changes over time
5. **Reference from code** - link in docstrings/comments

## Examples

### Feature PRD Example
See: `docs/prd/features/namespace_isolation.md` (to be created)

### Project PRD Example
Future: `docs/prd/projects/mcp_server_v2.md`

### ADR Example
Future: `docs/prd/architecture/ADR-0001-parser-registry-pattern.md`

## Questions?

- **"Should I create a PRD for this?"** → Use decision tree above
- **"Which template to use?"** → Feature vs Project criteria
- **"How detailed should it be?"** → Enough to identify tasks and dependencies
- **"What if implementation differs from PRD?"** → Update PRD with "Implementation Notes"

## References

- **RPG Method**: [Microsoft Research - Repository Planning Graph](https://arxiv.org/abs/TODO)
- **ADR Pattern**: [Michael Nygard - Documenting Architecture Decisions](http://thinkrelevance.com/blog/2011/11/15/documenting-architecture-decisions)
- **File Organization**: See `docs/guides/FILE_ORGANIZATION_GUIDE.md`
- **DoR/DoD Methodology**: See `.github/copilot-instructions.md`

---

**Last Updated**: 2026-01-04 (Task #10)  
**Version**: 1.0
