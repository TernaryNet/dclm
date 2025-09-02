#!/bin/bash

# Build the Docker image with DCLM and Python 3.10
echo "Building Docker image with DCLM and Python 3.10..."
docker build -t dclm-python310 .

# Test the image by running it and checking Python version
echo "Testing the Docker image..."
docker run --rm dclm-python310 python --version

echo "Docker image 'dclm-python310' built successfully!"
echo "To run the container: docker run -it -v /diskc/ternarynet/datasets:/datasets:ro -v /home/barry/ternarynet/results:/results dclm-python310 /bin/bash"