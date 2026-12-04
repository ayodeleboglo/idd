# Dockerfile — Multi-stage production build
#
# WHY MULTI-STAGE:
# The builder stage has compilers, dev dependencies, and build tools.
# The runtime stage has only what's needed to run the app.
# Result: smaller image, smaller attack surface, faster pulls.
#
# USAGE:
#   Build:   docker build -t myapp:latest .
#   Run:     docker run --env-file .env -p 3000:3000 myapp:latest
#   Compose: docker compose up
#
# CUSTOMISE: Replace the Node.js example below with your stack.
# Examples for Python and Go are commented at the bottom.

# ─────────────────────────────────────────────
# BUILD ARGS (injectable at build time for traceability)
# ─────────────────────────────────────────────
ARG NODE_VERSION=20
ARG APP_VERSION=dev
ARG BUILD_DATE
ARG GIT_SHA

# ─────────────────────────────────────────────
# STAGE 1: Dependencies
# Installs production dependencies only.
# Separated so Docker cache reuses this layer unless package.json changes.
# ─────────────────────────────────────────────
FROM node:${NODE_VERSION}-alpine AS deps

WORKDIR /app

# Copy only dependency manifests first — layer cache is invalidated only when
# these files change, not when source code changes.
COPY package.json package-lock.json* ./

RUN npm ci --omit=dev && \
    # Remove npm cache to keep the layer lean
    npm cache clean --force


# ─────────────────────────────────────────────
# STAGE 2: Builder
# Compiles/transpiles source code.
# Not present in the final image.
# ─────────────────────────────────────────────
FROM node:${NODE_VERSION}-alpine AS builder

WORKDIR /app

# Copy dependencies from deps stage
COPY --from=deps /app/node_modules ./node_modules

# Copy source
COPY . .

# Build the application
RUN npm run build


# ─────────────────────────────────────────────
# STAGE 3: Runtime
# The actual image that runs in production.
# Contains only: runtime, production deps, compiled app.
# ─────────────────────────────────────────────
FROM node:${NODE_VERSION}-alpine AS runtime

# Security: run as non-root user
# WHY: If the container is compromised, the attacker has limited privileges.
RUN addgroup --system --gid 1001 appgroup && \
    adduser  --system --uid 1001 --ingroup appgroup appuser

WORKDIR /app

# Copy only what's needed to run
COPY --from=deps    /app/node_modules ./node_modules
COPY --from=builder /app/dist         ./dist
COPY package.json ./

# OCI-compliant image labels for traceability
# These appear in Docker inspect and GitHub Container Registry metadata.
LABEL org.opencontainers.image.title="App"
LABEL org.opencontainers.image.version="${APP_VERSION}"
LABEL org.opencontainers.image.created="${BUILD_DATE}"
LABEL org.opencontainers.image.revision="${GIT_SHA}"
LABEL org.opencontainers.image.source="https://github.com/${GITHUB_REPOSITORY}"

# Environment defaults (override at runtime via --env-file or -e)
ENV NODE_ENV=production \
    PORT=3000

# Drop to non-root
USER appuser

EXPOSE ${PORT}

# HEALTHCHECK: Docker (and orchestrators like ECS/Kubernetes) use this to
# determine if the container is ready to serve traffic.
# Adjust the path to match your app's health endpoint.
HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
  CMD wget -qO- http://localhost:${PORT}/health || exit 1

# Start the application
CMD ["node", "dist/index.js"]


# ─────────────────────────────────────────────
# PYTHON ALTERNATIVE (replace stages above)
# ─────────────────────────────────────────────
# FROM python:3.12-slim AS runtime
#
# RUN addgroup --system --gid 1001 appgroup && \
#     adduser  --system --uid 1001 --ingroup appgroup appuser
#
# WORKDIR /app
#
# COPY requirements.txt .
# RUN pip install --no-cache-dir -r requirements.txt
#
# COPY --chown=appuser:appgroup . .
#
# ENV PORT=8000
# USER appuser
# EXPOSE ${PORT}
#
# HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
#   CMD curl -f http://localhost:${PORT}/health || exit 1
#
# CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]


# ─────────────────────────────────────────────
# GO ALTERNATIVE (replace stages above)
# ─────────────────────────────────────────────
# FROM golang:1.22-alpine AS builder
# WORKDIR /app
# COPY go.mod go.sum ./
# RUN go mod download
# COPY . .
# RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /app/server ./cmd/server
#
# FROM gcr.io/distroless/static-debian12 AS runtime
# COPY --from=builder /app/server /server
# USER nonroot:nonroot
# EXPOSE 8080
# HEALTHCHECK --interval=30s CMD ["/server", "-healthcheck"]
# ENTRYPOINT ["/server"]
