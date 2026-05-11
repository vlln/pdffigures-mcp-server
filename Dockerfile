FROM eclipse-temurin:11-jdk-alpine AS jre-builder
RUN jlink --add-modules java.base,java.desktop,java.xml,java.naming,java.logging,java.management --output /opt/jre-minimal

FROM python:3.11-alpine

COPY --from=jre-builder /opt/jre-minimal /opt/java

RUN apk add --no-cache \
    tesseract-ocr \
    tesseract-ocr-data-eng \
    leptonica

COPY requirements.txt /tmp/
RUN pip install --no-cache-dir --no-compile -r /tmp/requirements.txt \
    && rm -rf /usr/local/lib/python3.11/site-packages/pip \
    && rm -rf /usr/local/lib/python3.11/site-packages/pip-*.dist-info \
    && rm -rf /usr/local/lib/python3.11/site-packages/setuptools \
    && rm -rf /usr/local/lib/python3.11/site-packages/setuptools-*.dist-info \
    && find /usr/local/lib/python3.11 -name '__pycache__' -type d -exec rm -rf {} + 2>/dev/null || true

COPY pdffigures2.jar /pdffigures2/
COPY app/ /app/

WORKDIR /app

ENV JAVA_HOME=/opt/java
ENV PATH="$JAVA_HOME/bin:$PATH"
ENV JAVA_OPTS="-XX:MaxRAMPercentage=75.0"
ENV PDFFIGURES_JAR_PATH=/pdffigures2/pdffigures2.jar
ENV PDFFIGURES_WORK_DIR=/pdffigures2
ENV OUTPUT_DIR=/app/outputs
ENV RESOURCE_BASE_URL=http://localhost:5001
ENV LOG_LEVEL=INFO

EXPOSE 5001
ENTRYPOINT ["python", "-m", "uvicorn", "app:app"]
CMD ["--host", "0.0.0.0", "--port", "5001", "--log-level", "info"]