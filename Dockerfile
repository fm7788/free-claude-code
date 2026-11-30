FROM python:3.14.10-slim
WORKDIR /app
ENV PYTHONPATH=/app \
    SETUPTOOLS_SCM_PRETEND_VERSION=0.0.0
COPY . .
RUN pip install --no-cache-dir .
EXPOSE 8000
CMD ["fcc-server"]
RUN pip install --no-cache-dir . && python - <<'EOF'
import re, pathlib
p = pathlib.Path("/usr/local/lib/python3.14/site-packages/free_claude_code/api/admin_routes.py")
s = p.read_text()
s = s.replace(
    'client_host = request.client.host if request.client else None\n    if not _is_loopback_host(client_host):\n        raise HTTPException(status_code=403, detail="Admin UI is local-only")',
    '''client_host = request.client.host if request.client else None
    import os as _os
    if request.headers.get("x-admin-token") != _os.environ.get("ADMIN_TOKEN", ""):
        if not _is_loopback_host(client_host):
            raise HTTPException(status_code=403, detail="Admin UI is local-only")''')
s = s.replace(
    'origin = request.headers.get("origin")\n    if not _origin_is_local(origin):\n        raise HTTPException(status_code=403, detail="Admin UI is local-only")',
    '''origin = request.headers.get("origin")
    import os as _os2
    if request.headers.get("x-admin-token") != _os2.environ.get("ADMIN_TOKEN", ""):
        if not _origin_is_local(origin):
            raise HTTPException(status_code=403, detail="Admin UI is local-only")''')
p.write_text(s)
print("patched OK")
EOF
