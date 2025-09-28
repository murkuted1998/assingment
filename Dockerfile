FROM ubuntu:22.04


# Install dependencies required by wisecow script
RUN apt-get update && \
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
fortune-mod cowsay ca-certificates curl bash && \
rm -rf /var/lib/apt/lists/*
# Create app directory
WORKDIR /wisecow

# Copy application files (adjust if wisecow is organized differently)
COPY . /wisecow


# Make script executable
RUN chmod +x ./wisecow.sh


# Expose the default port used by wisecow (4499)
EXPOSE 4499
CMD ["/bin/bash", "-c", "./wisecow.sh"]
