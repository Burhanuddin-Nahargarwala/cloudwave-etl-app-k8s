# ── Stage 1: Builder ──────────────────────────────────────────
# Install dependencies in an isolated layer so they are not
# rebuilt on every code change (Docker layer cache).
FROM python:3.11-slim AS builder

WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir --target=/build/packages -r requirements.txt

# ── Stage 2: Production image ─────────────────────────────────
# Copy only the installed packages and application code.
# No build tools, no pip cache — keeps the final image small.
FROM python:3.11-slim

WORKDIR /app

# Copy installed packages from builder stage
COPY --from=builder /build/packages /usr/local/lib/python3.11/site-packages

# Copy application source
COPY app/ ./app/

CMD ["python", "app/etl_script.py"]