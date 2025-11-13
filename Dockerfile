# 1. Base image with Python
FROM python:3.10-slim

# 2. Set working directory inside the container
WORKDIR /app

# 3. Install system dependencies (for Rasa + spaCy, etc.)
RUN apt-get update && apt-get install -y \
    build-essential \
    wget \
    git \
    && rm -rf /var/lib/apt/lists/*

# 4. Copy only requirements first (for Docker caching)
COPY requirements.txt ./requirements.txt

# 5. Install Python deps
RUN pip install --no-cache-dir -r requirements.txt

# 6. Copy the rest of your Rasa project
COPY . .

# 7. (Optional but good) Train model at build time
# If you already have models/ from local training, you can skip this
# and just COPY the models folder (already done above).
RUN rasa train

# 8. Expose the port Rasa uses
EXPOSE 5005

# 9. Default command to run Rasa server with API enabled
CMD ["rasa", "run", "--enable-api", "--cors", "*", "--port", "5005"]
