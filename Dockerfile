# Use Python 3.9 slim image
FROM python:3.9-slim

# Set working directory
WORKDIR /app

# Copy requirements and install dependencies
COPY backend_requirements.txt .
RUN pip install --no-cache-dir -r backend_requirements.txt

# Copy application code
COPY backend_api.py .

# Expose port
EXPOSE 5000

# Run the application
CMD ["python", "backend_api.py"]