# ── Stage 1: Builder ──────────────────────────────────────────────────────────
# Install dependencies in an isolated layer.
# This keeps the final image clean — only production dependencies are copied over.
FROM python:3.11-slim AS builder

WORKDIR /app

# Copy only the requirements file first.
# Docker caches this layer — if requirements.txt hasn't changed,
# pip install is skipped on subsequent builds (faster builds).
COPY requirements.txt .

RUN pip install --no-cache-dir --prefix=/install -r requirements.txt


# ── Stage 2: Final Image ──────────────────────────────────────────────────────
# Start fresh from the same base. No build tools, no cache, smaller image.
FROM python:3.11-slim

WORKDIR /app

# Copy installed packages from the builder stage
COPY --from=builder /install /usr/local

# Copy application source code
COPY . .

# Run as a non-root user — security best practice (DevNexus engineering policy)
RUN useradd --no-create-home --shell /bin/false appuser
USER appuser

# Expose the port Flask listens on
EXPOSE 5000

# Health check — Kubernetes will also define its own probes,
# but this lets Docker itself monitor container health
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/health')"

# Start the application
CMD ["python", "app.py"]
