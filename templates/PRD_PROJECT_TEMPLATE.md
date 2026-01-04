# Project PRD: [Project Name] (RPG Method)

**Status**: [DRAFT | IN REVIEW | APPROVED | IN PROGRESS | COMPLETED]  
**Created**: YYYY-MM-DD  
**Updated**: YYYY-MM-DD  
**Owner**: [Name/Team]  
**Related TASKs**: [Links to TASK*_DoR.md files]

---

## Project Overview

### Problem Statement
[High-level description of the complex problem this project solves. This should be a multi-faceted challenge requiring multiple features and subsystems.]

**Example (redis_wrapper context)**:
> The current redis_wrapper lacks comprehensive observability and debugging capabilities. When issues occur in production, developers have no visibility into request patterns, error rates, or performance bottlenecks. The project aims to implement a complete observability stack: metrics (Prometheus), distributed tracing (OpenTelemetry), structured logging, and real-time dashboards (Grafana).

### Success Criteria
[Measurable outcomes that define project completion.]

**Example**:
- All API endpoints emit metrics (latency, error rate, throughput)
- 100% of requests have distributed trace IDs
- <1 minute to identify root cause of production issues
- Grafana dashboards available for all critical metrics
- Zero-downtime deployment of monitoring infrastructure

### Stakeholders
[Who benefits from or is affected by this project?]

**Example**:
- **Operations Team**: Primary users of monitoring dashboards
- **Development Team**: Debug production issues faster
- **Product Management**: Visibility into API usage patterns
- **External Users**: Improved reliability through faster incident response

---

## Repository Planning Graph (RPG)

### Capability Decomposition
[Break down the project into high-level capabilities, then features, then modules.]

#### Capability 1: Metrics Collection
[What problem does this capability solve?]

**Features**:
- **Feature 1.1**: Prometheus metrics endpoint
  - **Description**: Expose `/metrics` endpoint with request counters, latency histograms
  - **Modules**: `app/middleware/metrics_middleware.py`, `app/api/routes_metrics.py`
  - **Dependencies**: [List feature IDs this depends on]

- **Feature 1.2**: Custom business metrics
  - **Description**: Track parser usage, A-Parser queue depth, Redis operation counts
  - **Modules**: `app/services/metrics_collector.py`, update `ParserRegistry`
  - **Dependencies**: [1.1] (requires metrics endpoint)

**Example (complete capability tree)**:

```
Capability 1: Metrics Collection (M1)
├── Feature 1.1: Prometheus endpoint (F1.1) [foundational]
│   ├── Module: metrics_middleware.py
│   ├── Module: routes_metrics.py
│   └── Dependencies: None
│
├── Feature 1.2: Custom business metrics (F1.2) [depends: F1.1]
│   ├── Module: metrics_collector.py
│   ├── Module: ParserRegistry updates
│   └── Dependencies: F1.1
│
└── Feature 1.3: Metrics aggregation (F1.3) [depends: F1.2]
    ├── Module: metrics_aggregator.py
    └── Dependencies: F1.2

Capability 2: Distributed Tracing (M2)
├── Feature 2.1: OpenTelemetry integration (F2.1) [foundational]
│   ├── Module: tracing_middleware.py
│   ├── Module: tracer.py
│   └── Dependencies: None
│
├── Feature 2.2: Span instrumentation (F2.2) [depends: F2.1]
│   ├── Module: Update all service classes
│   ├── Module: Update RedisClient
│   └── Dependencies: F2.1
│
└── Feature 2.3: Trace context propagation (F2.3) [depends: F2.2]
    ├── Module: Update middleware chain
    ├── Module: MCP tracing support
    └── Dependencies: F2.1, F2.2

Capability 3: Structured Logging (M3)
├── Feature 3.1: JSON log format (F3.1) [foundational]
│   ├── Module: logging_config.py
│   └── Dependencies: None
│
└── Feature 3.2: Context injection (F3.2) [depends: F3.1, F2.1]
    ├── Module: logging_middleware.py
    └── Dependencies: F3.1, F2.1 (needs trace IDs)

Capability 4: Monitoring Infrastructure (M4)
├── Feature 4.1: Prometheus deployment (F4.1) [depends: F1.1]
│   ├── Module: docker/prometheus.yml
│   └── Dependencies: F1.1
│
├── Feature 4.2: Grafana setup (F4.2) [depends: F4.1]
│   ├── Module: docker/grafana/
│   └── Dependencies: F4.1
│
└── Feature 4.3: Alerting rules (F4.3) [depends: F4.1, F4.2]
    ├── Module: config/alerts.yml
    └── Dependencies: F4.1, F4.2
```

---

## Feature Dependency Graph

### Topological Ordering
[Order features for implementation based on dependencies.]

```
Level 0 (Foundation - no dependencies):
- F1.1: Prometheus endpoint
- F2.1: OpenTelemetry integration
- F3.1: JSON log format

Level 1 (Depends on Level 0):
- F1.2: Custom business metrics (requires F1.1)
- F2.2: Span instrumentation (requires F2.1)

Level 2 (Depends on Level 1):
- F1.3: Metrics aggregation (requires F1.2)
- F2.3: Trace context propagation (requires F2.1, F2.2)
- F3.2: Context injection (requires F3.1, F2.1)

Level 3 (Depends on Level 2):
- F4.1: Prometheus deployment (requires F1.1)

Level 4 (Depends on Level 3):
- F4.2: Grafana setup (requires F4.1)

Level 5 (Depends on Level 4):
- F4.3: Alerting rules (requires F4.1, F4.2)
```

**Implementation Strategy**:
1. Implement all Level 0 features in parallel (independent)
2. Once Level 0 complete, start Level 1 (can be parallel within level)
3. Continue until all levels complete

**Critical Path** (longest dependency chain):
F1.1 → F1.2 → F1.3 → F4.1 → F4.2 → F4.3 (6 features)

---

## Structural Decomposition

### Repository Structure

```
app/
├── middleware/
│   ├── metrics_middleware.py       # NEW: Request metrics collection
│   ├── tracing_middleware.py       # NEW: OpenTelemetry integration
│   └── logging_middleware.py       # NEW: Structured logging
│
├── services/
│   ├── metrics_collector.py        # NEW: Business metrics
│   ├── tracer.py                   # NEW: Tracing utilities
│   └── parser_registry.py          # MODIFIED: Add metrics
│
├── api/
│   └── routes_metrics.py           # NEW: /metrics endpoint
│
└── core/
    └── logging_config.py           # MODIFIED: JSON format

config/
├── prometheus.yml                  # NEW: Prometheus config
└── alerts.yml                      # NEW: Alerting rules

docker/
├── docker-compose.yml              # MODIFIED: Add Prometheus, Grafana
└── grafana/
    └── dashboards/                 # NEW: Pre-built dashboards
        ├── overview.json
        └── parsers.json
```

### Module Definitions

#### Module: MetricsMiddleware (`app/middleware/metrics_middleware.py`)
**Responsibility**: Collect request-level metrics for all API endpoints

**Exports**:
- `MetricsMiddleware` class (FastAPI middleware)
- Metrics:
  - `http_requests_total` (counter): Total requests by endpoint, method, status
  - `http_request_duration_seconds` (histogram): Request latency
  - `http_requests_in_progress` (gauge): Active requests

**Dependencies**:
- `prometheus_client` library
- FastAPI middleware system

**Integration Points**:
- Applied globally to all routes
- Metrics exposed at `/metrics` endpoint

---

#### Module: MetricsCollector (`app/services/metrics_collector.py`)
**Responsibility**: Custom business metrics for redis_wrapper

**Exports**:
- `MetricsCollector` class (singleton)
- Metrics:
  - `parser_requests_total` (counter): Parser calls by parser ID
  - `aparser_queue_depth` (gauge): Current A-Parser queue size
  - `redis_operations_total` (counter): Redis ops by operation type
  - `redis_operation_duration_seconds` (histogram): Redis op latency

**Dependencies**:
- `prometheus_client` library
- `RedisClient`, `ParserRegistry`

**Integration Points**:
- Called by `ParserRegistry` on each parser call
- Called by `RedisClient` wrapper methods
- Polled by Prometheus scraper

---

#### Module: TracingMiddleware (`app/middleware/tracing_middleware.py`)
**Responsibility**: Distributed tracing for all requests

**Exports**:
- `TracingMiddleware` class (FastAPI middleware)
- `get_current_span()` function: Access current span in request context
- Trace headers: `X-Trace-ID`, `X-Span-ID` added to responses

**Dependencies**:
- `opentelemetry-api` library
- `opentelemetry-sdk` library
- `opentelemetry-instrumentation-fastapi`

**Integration Points**:
- Applied globally to all routes
- Automatic instrumentation of FastAPI
- Manual spans added in service layer

---

## Implementation Phases

### Phase 0: Foundation
**Goal**: Set up core monitoring infrastructure

**Entry Criteria**: Clean main branch, all existing tests passing

**Features to Implement**:
- F1.1: Prometheus endpoint
- F2.1: OpenTelemetry integration
- F3.1: JSON log format

**Tasks** (converted to TASK DoR/DoD):
- [ ] **TASK11**: Implement Prometheus metrics endpoint
  - Add `prometheus_client` dependency
  - Create `MetricsMiddleware`
  - Create `/metrics` route
  - Test: Endpoint returns Prometheus format
  - **Estimated**: 3-4 hours

- [ ] **TASK12**: Integrate OpenTelemetry
  - Add OpenTelemetry dependencies
  - Create `TracingMiddleware`
  - Configure tracer with Jaeger exporter
  - Test: Traces appear in Jaeger UI
  - **Estimated**: 4-5 hours

- [ ] **TASK13**: Convert to JSON logging
  - Update `logging_config.py` for JSON format
  - Add structured fields (trace_id, request_id)
  - Test: Logs are valid JSON
  - **Estimated**: 2-3 hours

**Exit Criteria**: 
- All Level 0 features complete
- Tests passing
- Documentation updated

**Delivers**: Basic monitoring foundation

**Total Effort**: 9-12 hours

---

### Phase 1: Instrumentation
**Goal**: Add metrics and tracing to existing code

**Entry Criteria**: Phase 0 complete

**Features to Implement**:
- F1.2: Custom business metrics
- F2.2: Span instrumentation

**Tasks**:
- [ ] **TASK14**: Add parser metrics
  - Update `ParserRegistry` to track calls
  - Add queue depth monitoring
  - Create `MetricsCollector` service
  - Test: Metrics update on parser calls
  - **Estimated**: 4-5 hours

- [ ] **TASK15**: Instrument service layer
  - Add spans to `RedisClient` methods
  - Add spans to `ParserRegistry` methods
  - Add spans to MCP handlers
  - Test: Spans appear with correct hierarchy
  - **Estimated**: 5-6 hours

**Exit Criteria**:
- All Level 1 features complete
- Business metrics appear in `/metrics`
- Traces show service boundaries

**Delivers**: Comprehensive instrumentation

**Total Effort**: 9-11 hours

---

### Phase 2: Advanced Features
**Goal**: Metrics aggregation, trace propagation, context injection

**Entry Criteria**: Phase 1 complete

**Features to Implement**:
- F1.3: Metrics aggregation
- F2.3: Trace context propagation
- F3.2: Context injection

**Tasks**:
- [ ] **TASK16**: Implement metrics aggregation
  - Create aggregated views (per-parser stats, hourly rollups)
  - Add summary endpoint `/metrics/summary`
  - Test: Aggregations are correct
  - **Estimated**: 3-4 hours

- [ ] **TASK17**: Propagate trace context
  - Add trace ID to Redis calls
  - Add trace ID to A-Parser tasks
  - Add trace ID to MCP responses
  - Test: Trace IDs flow through entire system
  - **Estimated**: 4-5 hours

- [ ] **TASK18**: Inject logging context
  - Update all log calls to include trace_id
  - Add request_id to all logs
  - Add user context where available
  - Test: Logs can be correlated with traces
  - **Estimated**: 3-4 hours

**Exit Criteria**:
- All Level 2 features complete
- End-to-end tracing works
- Logs are fully contextualized

**Delivers**: Production-grade observability

**Total Effort**: 10-13 hours

---

### Phase 3: Infrastructure Deployment
**Goal**: Deploy Prometheus, Grafana, configure alerts

**Entry Criteria**: Phase 2 complete

**Features to Implement**:
- F4.1: Prometheus deployment
- F4.2: Grafana setup
- F4.3: Alerting rules

**Tasks**:
- [ ] **TASK19**: Deploy Prometheus
  - Update `docker-compose.yml` to add Prometheus service
  - Configure scrape targets
  - Test: Prometheus scrapes metrics successfully
  - **Estimated**: 2-3 hours

- [ ] **TASK20**: Set up Grafana
  - Add Grafana service to docker-compose
  - Create data source pointing to Prometheus
  - Import pre-built dashboards
  - Test: Dashboards display live data
  - **Estimated**: 3-4 hours

- [ ] **TASK21**: Configure alerting
  - Create alerting rules in `config/alerts.yml`
  - Configure alert destinations (email, Slack)
  - Test: Alerts fire on threshold breach
  - **Estimated**: 2-3 hours

**Exit Criteria**:
- All Level 3+ features complete
- Monitoring stack fully operational
- Alerts configured and tested

**Delivers**: Complete observability platform

**Total Effort**: 7-10 hours

---

### Phase 4: Documentation & Optimization
**Goal**: Complete project with docs and performance tuning

**Entry Criteria**: Phase 3 complete

**Tasks**:
- [ ] **TASK22**: Write observability guide
  - Create `docs/guides/OBSERVABILITY_GUIDE.md`
  - Document all metrics and their meanings
  - Explain how to use Grafana dashboards
  - Explain how to interpret traces
  - **Estimated**: 3-4 hours

- [ ] **TASK23**: Performance optimization
  - Benchmark overhead of metrics collection
  - Optimize hot paths if needed
  - Configure sampling for high-volume traces
  - Test: <5% performance overhead
  - **Estimated**: 4-5 hours

- [ ] **TASK24**: Integration testing
  - End-to-end tests for complete monitoring flow
  - Load testing with metrics enabled
  - Chaos testing (simulate failures, verify alerts)
  - **Estimated**: 4-5 hours

**Exit Criteria**:
- All documentation complete
- Performance acceptable
- Integration tests passing

**Delivers**: Production-ready observability

**Total Effort**: 11-14 hours

---

## Total Project Estimates

**Total Effort**: 46-60 hours (approximately 6-8 days for one developer)

**Critical Path** (longest dependency chain):
TASK11 → TASK14 → TASK16 → TASK19 → TASK20 → TASK21 (approx. 20-25 hours)

**Parallelization Opportunities**:
- Phase 0: TASK11, TASK12, TASK13 can run in parallel
- Phase 1: TASK14, TASK15 can overlap
- Phase 2: TASK16, TASK17, TASK18 can overlap
- Phase 4: TASK22, TASK23, TASK24 can overlap

**Optimized Schedule** (with parallelization): 4-5 days

---

## Test Strategy

### Testing Pyramid

```
        /\
       /E2E\       ← 10% (Full observability flow)
      /------\
     /Integration\ ← 30% (Middleware + Services)
    /------------\
   /  Unit Tests  \ ← 60% (Individual modules)
  /----------------\
```

### Coverage Requirements
- Line coverage: 90% minimum for new code
- Branch coverage: 85% minimum
- Critical paths: 100% (metrics collection, trace propagation)

### Test Phases

#### Phase 0 Tests
- Unit: MetricsMiddleware exports correct Prometheus format
- Unit: TracingMiddleware creates spans
- Unit: JSON logs are valid and parseable
- Integration: `/metrics` endpoint returns 200
- Integration: Traces appear in Jaeger

#### Phase 1 Tests
- Unit: MetricsCollector updates counters correctly
- Unit: Service methods create child spans
- Integration: Parser calls increment metrics
- Integration: Redis calls have spans with correct attributes

#### Phase 2 Tests
- Unit: Metrics aggregation calculations
- Unit: Trace ID propagation through context
- Integration: End-to-end trace from request to A-Parser
- Integration: Logs contain correct trace IDs

#### Phase 3 Tests
- Integration: Prometheus scrapes successfully
- Integration: Grafana displays live metrics
- Integration: Alerts fire within SLA (1 minute of threshold breach)
- E2E: Full monitoring stack survives service restart

#### Phase 4 Tests
- Performance: <5% overhead with metrics enabled
- Performance: <10% overhead with tracing enabled
- Load: System handles 1000 req/sec with monitoring
- Chaos: Alerts fire when services fail

---

## Architecture Decisions

### ADR-0001: Prometheus for Metrics
**Decision**: Use Prometheus + Grafana for metrics

**Rationale**:
- Industry standard for time-series metrics
- Excellent Grafana integration
- Pull-based model (scraping)
- Powerful query language (PromQL)

**Alternatives Considered**:
- StatsD + Graphite: Push-based, requires aggregation server
- CloudWatch: Vendor lock-in, costs
- InfluxDB: More complex setup

**Trade-offs**:
- ✅ Simple deployment (single binary)
- ✅ Rich ecosystem (exporters, integrations)
- ✅ No client-side aggregation needed
- ❌ Pull model requires open port (acceptable in our network)

**Implementation**: See TASK11, TASK19, TASK20

---

### ADR-0002: OpenTelemetry for Tracing
**Decision**: Use OpenTelemetry with Jaeger backend

**Rationale**:
- Vendor-neutral standard (CNCF project)
- Auto-instrumentation for FastAPI
- Compatible with multiple backends
- Active community

**Alternatives Considered**:
- Zipkin: Less feature-rich
- AWS X-Ray: Vendor lock-in
- Datadog: Costs, proprietary

**Trade-offs**:
- ✅ Future-proof (standard protocol)
- ✅ Easy migration between backends
- ✅ Rich context propagation
- ❌ Some learning curve (acceptable)

**Implementation**: See TASK12, TASK15, TASK17

---

### ADR-0003: Sampling Strategy
**Decision**: Use adaptive sampling (100% for errors, 10% for success)

**Rationale**:
- Balance between visibility and overhead
- Always capture failures (debug priority)
- Statistical sample of successful requests
- Adjustable per environment

**Alternatives Considered**:
- 100% sampling: Too much overhead, storage costs
- Fixed 1% sampling: Might miss rare errors
- No sampling: Unacceptable overhead

**Trade-offs**:
- ✅ Low overhead
- ✅ Complete error visibility
- ❌ Might miss some patterns in successful requests (acceptable)

**Implementation**: Configured in TASK12, tuned in TASK23

---

## Risks & Mitigations

### Technical Risks

**Risk**: Metrics collection adds latency to critical paths
- **Impact**: High (affects user experience)
- **Likelihood**: Medium (depends on implementation)
- **Mitigation**: Benchmark early (Phase 0), optimize in Phase 4
- **Threshold**: Reject if >5% overhead
- **Fallback**: Make metrics optional via feature flag

**Risk**: Tracing context not propagated through entire stack
- **Impact**: Medium (incomplete traces)
- **Likelihood**: Medium (complex async code)
- **Mitigation**: Comprehensive testing in Phase 2, use context managers
- **Threshold**: 95% of requests must have complete traces
- **Fallback**: Add manual instrumentation where auto-instrumentation fails

**Risk**: Prometheus storage grows too large
- **Impact**: Low (disk space)
- **Likelihood**: Medium (depends on cardinality)
- **Mitigation**: Set retention period (30 days), limit label cardinality
- **Threshold**: <10GB for 30 days
- **Fallback**: Add Thanos for long-term storage

### Project Risks

**Risk**: Scope creep (adding custom metrics for every edge case)
- **Impact**: Medium (delays completion)
- **Likelihood**: High (common request)
- **Mitigation**: Strict criteria for new metrics (must serve alert or dashboard)
- **Threshold**: No more than 50 unique metrics
- **Fallback**: Defer non-critical metrics to Phase 5

**Risk**: Integration with A-Parser breaks
- **Impact**: High (core feature)
- **Likelihood**: Low (tracing is non-invasive)
- **Mitigation**: Feature flag for tracing, comprehensive tests
- **Threshold**: Zero A-Parser integration breakage
- **Fallback**: Disable tracing for A-Parser calls only

---

## Success Validation

### Phase Completion Criteria

#### Phase 0 Validation
- [ ] `/metrics` endpoint returns valid Prometheus format
- [ ] At least 5 metrics are exported
- [ ] Traces appear in Jaeger UI
- [ ] JSON logs are parseable
- [ ] All tests pass

#### Phase 1 Validation
- [ ] Parser calls increment `parser_requests_total`
- [ ] Queue depth metric updates every 10s
- [ ] Redis operations create child spans
- [ ] Traces show correct parent-child relationships
- [ ] All tests pass

#### Phase 2 Validation
- [ ] Trace IDs flow from request → Redis → A-Parser
- [ ] All logs include `trace_id` field
- [ ] Metrics aggregation endpoint works
- [ ] Can correlate logs with traces
- [ ] All tests pass

#### Phase 3 Validation
- [ ] Prometheus successfully scrapes `/metrics`
- [ ] Grafana displays all metrics
- [ ] Dashboards show live data
- [ ] Alerts fire within 1 minute of threshold breach
- [ ] All tests pass

#### Phase 4 Validation
- [ ] Observability guide is complete and accurate
- [ ] Performance overhead <5%
- [ ] Load tests pass with monitoring enabled
- [ ] Chaos tests trigger expected alerts
- [ ] All integration tests pass

---

## Post-Implementation Review

**Implementation Notes**:
[Add after implementation]

- [ ] What changed from the plan?
- [ ] What challenges were encountered?
- [ ] What worked well?
- [ ] What would you do differently?

**Metrics**:
[Add after implementation]

- Actual time spent: X hours
- Estimated vs actual: X% accuracy
- Code churn (lines added/deleted/modified)
- Bug count found in testing
- Performance impact measured

---

## Related Documents

- **Feature PRDs**: [Links to individual feature PRDs if they exist]
- **ADRs**: ADR-0001, ADR-0002, ADR-0003 (created during this project)
- **TASK Documentation**: TASK11-TASK24 (DoR/DoD files)
- **User Guides**: `docs/guides/OBSERVABILITY_GUIDE.md` (created in Phase 4)
- **API Documentation**: Updated `/docs` with new endpoints

---

## Appendix A: RPG Method Notes

**What is RPG?**
Repository Planning Graph is a method from Microsoft Research for planning large software projects. Key principles:

1. **Functional Decomposition**: Break capabilities into features into modules
2. **Explicit Dependencies**: Every feature lists what it depends on
3. **Topological Ordering**: Implement in dependency order
4. **Structural Mapping**: Features map to specific files/modules

**Why RPG for this project?**
- Complex observability stack has many interdependencies
- Need clear implementation order
- Multiple team members may work in parallel
- Easy to track progress (features are atomic units)

**RPG Adaptations for redis_wrapper**:
- Integrated with TASK DoR/DoD methodology
- Each feature becomes one or more TASKs
- Dependencies inform TASK ordering
- Module mapping guides file organization

---

## Appendix B: Glossary

- **Capability**: High-level system capability (e.g., "Metrics Collection")
- **Feature**: Specific implementation unit (e.g., "Prometheus endpoint")
- **Module**: Code artifact (file or class)
- **Span**: Unit of work in distributed tracing
- **Trace**: Complete request flow through system
- **Scrape**: Prometheus pulling metrics from target
- **Cardinality**: Number of unique time series (metrics × labels)
- **Sampling**: Capturing subset of traces to reduce overhead

---

**Template Version**: 1.0  
**Last Updated**: 2026-01-04  
**Based on**: RPG method (Microsoft Research), redis_wrapper patterns, DoR/DoD methodology
