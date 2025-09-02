#!/bin/bash

dt=`date +%Y%m%d_%H%M%S`

if [ $? -gt 0 ]; then
	docker_inst_name=$1
else
	docker_inst_name=dclm_gpu_${dt}
fi

large_disk=/diskc/ternarynet
inst_path=${HOME}/ternarynet/dclm
datasets_dir=${large_disk}/datasets:/datasets
results_dir=${large_disk}/processing/results:/results
dclm_dir=${inst_path}:/app/dclm
dclm_bash_history=/home/barry/ternarynet/dclm_work/.docker_bash_history:/root/.bash_history
timezone="-v /etc/timezone:/etc/timezone:ro -v /etc/localtime:/etc/localtime:ro"
dir_shares="-v ${datasets_dir} -v ${results_dir} -v ${dclm_dir} -v ${dclm_bash_history}"
shm_size=60g
ray_dashboard_port_map="-p 8265:8265"

#gpus=device=0
gpus=all

flags="--name ${docker_inst_name} --gpus ${gpus} --shm-size ${shm_size} ${ray_dashboard_port_map} -it ${dir_shares} ${timezone}"

printf "Running: docker run ${flags} dclm-python310 /bin/bash\n"
docker run ${flags} dclm-python310 /bin/bash