FROM python:3.12-slim
WORKDIR /app
ENV PYTHONPATH=/app \
    SETUPTOOLS_SCM_PRETEND_VERSION=0.0.0
COPY . .
RUN pip install --no-cache-dir .
EXPOSE 8000
CMD ["uvicorn", "free_claude_code.api.app:create_app", "--factory", "--host", "0.0.0.0", "--port", "8000"]
