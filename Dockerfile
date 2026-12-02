FROM python:3.14.10-slim
WORKDIR /app
ENV PYTHONPATH=/app \
    SETUPTOOLS_SCM_PRETEND_VERSION=0.0.0 \
    FCC_OPEN_BROWSER=0
COPY . .
RUN pip install --no-cache-dir .
EXPOSE 8082
CMD ["fcc-server"]
