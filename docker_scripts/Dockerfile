# Use Python 3.10 as base image
FROM python:3.10-slim

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    build-essential \
    systemd \
    curl \
    gnupg \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
RUN pip install --upgrade pip

# Install Claude Code
RUN curl -fsSL https://claude.ai/install.sh | bash

# Add to PATH
ENV PATH="/root/.local/bin:$PATH"

# Verify installation
RUN claude --version

RUN apt-get update && apt-get install -y cmake g++ vim
# RUN update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-9 90
RUN rm -rf /var/lib/apt/lists/*

# Install GPU support - This is run on Host not image!
#RUN curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg && \
#    curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
#    sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
#    tee /etc/apt/sources.list.d/nvidia-container-toolkit.list && \
#    apt-get update && apt-get install -y nvidia-container-toolkit

# Link to a Repo cloned on the host drive so that
# my branch can be used.
## Clone DCLM repository to 
RUN git clone https://github.com/mlfoundations/dclm.git dclm_main

# Change to DCLM main directory and install dependencies
RUN cd dclm_main && pip install -r requirements.txt

WORKDIR /app/dclm

# Install DCLM module after launch as linking it to 
# My Repo branch
## Install DCLM module
#RUN python3 setup.py install

# Set the default command
CMD ["python", "--version"]
