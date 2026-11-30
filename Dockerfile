FROM python:3.14.10-slim
WORKDIR /app
ENV PYTHONPATH=/app \
    SETUPTOOLS_SCM_PRETEND_VERSION=0.0.0
COPY . .
RUN pip install --no-cache-dir . && python - <<'EOF'
import pathlib
p = pathlib.Path("/usr/local/lib/python3.14/site-packages/free_claude_code/api/admin_routes.py")
s = p.read_text()
old = '''def require_loopback_admin(request: Request) -> None:
    """Allow admin access only from the local machine."""
    client_host = request.client.host if request.client else None
    if not _is_loopback_host(client_host):
        raise HTTPException(status_code=403, detail="Admin UI is local-only")
    origin = request.headers.get("origin")
    if not _origin_is_local(origin):
        raise HTTPException(status_code=403, detail="Admin UI is local-only")'''
new = '''def require_loopback_admin(request: Request) -> None:
    """Allow admin access from loopback, or with the admin token cookie/header."""
    import os as _os
    _expected = _os.environ.get("ADMIN_TOKEN", "")
    if _expected:
        supplied = (
            request.headers.get("x-admin-token")
            or request.query_params.get("key")
            or request.cookies.get("admin_token")
        )
        if supplied == _expected:
            return
    client_host = request.client.host if request.client else None
    if not _is_loopback_host(client_host):
        raise HTTPException(status_code=403, detail="Admin UI is local-only")
    origin = request.headers.get("origin")
    if not _origin_is_local(origin):
        raise HTTPException(status_code=403, detail="Admin UI is local-only")'''
assert old in s, "patch target not found - FCC source may have changed"
p.write_text(s.replace(old, new))
print("admin patch OK")
EOF
EXPOSE 8082
CMD ["fcc-server"]
