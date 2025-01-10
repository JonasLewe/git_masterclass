FROM python:3.12-slim

WORKDIR /app

# Install dependencies first for better layer caching
COPY practice_files/webapp/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY practice_files/webapp/ ./webapp/

EXPOSE 5000

ENV FLASK_APP=webapp.app
ENV FLASK_ENV=production

CMD ["flask", "run", "--host=0.0.0.0"]
