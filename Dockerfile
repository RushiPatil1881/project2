
FROM python:3.12-slim

# Set working directory
WORKDIR /app

# Copy requirements
COPY application/requirements.txt .

# Install dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY application/ .

# Expose Flask application port
EXPOSE 5000

# Run application
CMD ["python", "app.py"]

