#!/bin/bash

# Check if local ray cluster is running
ray status > /dev/null
if [ $? -ne 0 ]; then
	object_store_memory_GB=40
	object_store_memory=$((${object_store_memory_GB}*1000000000))
	printf "Launching ray with ${object_store_memory_GB}GB memory!\n"
	ray start --head --port 6379 --object-store-memory ${object_store_memory} --dashboard-host=0.0.0.0
	# ray start --head --port 6379 ----dashboard-host=0.0.0.0
else
	printf "Ray running OK.\n"
fi
