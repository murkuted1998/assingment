FROM ubuntu:latest

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV PORT 4499

# Install necessary packages: cowsay, fortune-mod, and netcat (netcat-openbsd)
# We also include bash for the script and procps for general utility, and clean up afterwards.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        cowsay \
        fortune-mod \
        netcat-openbsd \
        bash \
        procps && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Set the working directory
WORKDIR /app

# Copy the application script
COPY wisecow.sh /app/wisecow.sh
RUN chmod +x /app/wisecow.sh

# Expose the port where the netcat server will listen
EXPOSE $PORT

# The command to run the script when the container starts
CMD ["/app/wisecow.sh"]

