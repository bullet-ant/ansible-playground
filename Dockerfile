# Use a common base image like Ubuntu
FROM ubuntu:22.04

# Avoid prompts during installation
ARG DEBIAN_FRONTEND=noninteractive

# Install OpenSSH server and sudo
RUN apt-get update && apt-get install -y openssh-server sudo

# Create a non-root user for SSH access
RUN useradd -m -s /bin/bash admin && \
    echo "admin:password" | chpasswd && \
    adduser admin sudo

# Set up the SSH directory and authorized_keys for the new user
USER admin
WORKDIR /home/admin
RUN mkdir -p .ssh && \
    chmod 700 .ssh

# Copy the public key and set permissions
COPY --chown=admin:admin .ssh/authorized_keys .ssh/authorized_keys
RUN chmod 600 .ssh/authorized_keys

# Switch back to root to expose the port and start the SSH server
USER root
RUN mkdir /var/run/sshd
EXPOSE 22
CMD ["/usr/sbin/sshd", "-D"]