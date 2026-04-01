#!/bin/bash
# Usage:
# /scripts/run_proc.sh --readable_name <readable_name> --use_local_shards --num_shards 1 > /results/tests1.log 2>&1

cmdline=$*
dt=`date +%Y%m%d_%H%M%S`

# Need to run from DCLM directory
curdir=`pwd`
bname=`basename ${curdir}`
if [ "${bname}" != "dclm" ]; then
	printf "Need to run this from DCLM directory"
	exit 1
fi

scripts_dir=/app/dclm/ternarynet_scripts
configs_dir=/app/dclm/ternarynet_configs
results_dir=/results
# data_item=/datasets/dclm/400m-1x/crawl\=CC-MAIN-2013-20/1368696382185/CC-MAIN-20130516092622-00084-ip-10-60-113-184.ec2.internal.jsonl.gz
source_ref_paths=""
readable_name=""
output_dir="${results_dir}/tests1"
config_path="${configs_dir}/orca_local.yaml"
source_name="cc_orca_local"

num_shards=""
start_shard=""
use_local_shards=n
local_shards_list=${results_dir}/all_shards_list.txt
raw_data_dirpath="/datasets/dclm/400m-1x"
source_ref_paths="${configs_dir}/CC_400m-1x.json"
force_dclm_install=n
overwrite=""

while [ $# -gt 0 ]; do
	if [ "$1" == "--all_shards" ]; then all_shards="$2"; shift
	elif [ "$1" == "--start_shard" ]; then start_shard="$2"; shift
	elif [ "$1" == "--local_shards_list" ]; then local_shards_list="$2"; shift
	elif [ "$1" == "--raw_data_dirpath" ]; then raw_data_dirpath="$2"; shift
	elif [ "$1" == "--num_shards" ]; then num_shards="$2"; shift
	elif [ "$1" == "--output_dir" ]; then output_dir="$2"; shift
	elif [ "$1" == "--config_path" ]; then config_path="$2"; shift
	elif [ "$1" == "--readable_name" ]; then readable_name="$2"; shift
	elif [ "$1" == "--source_name" ]; then source_name="$2"; shift
	elif [ "$1" == "--use_local_shards" ]; then use_local_shards=y
	elif [ "$1" == "--force_dclm_install" ]; then force_dclm_install=y
	elif [ "$1" == "--overwrite" ]; then overwrite="--overwrite"
	elif [ "$1" == "--source_ref_paths" ]; then
		while [ $# -gt 0 ]; do
			if [[ ("$2" != "--"*) ]]; then
				source_ref_paths="${source_ref_paths} $2"
			 	shift
		 	else
		 		break
	 		fi
		done
	# elif [ "$1" == "--eval_dataset_dirs" ]; then
	# 	while [ $# -gt 0 ]; do
	# 		if [[ ("$2" != "--"*) ]]; then
	# 			eval_dataset_all="${eval_dataset_all} $2"
	# 		 	shift
	# 	 	else
	# 	 		break
	#  		fi
	# 	done
	# elif [ "$1" == "--tokens" ]; then
	# 	while [ $# -gt 0 ]; do
	# 		if [[ ("$2" != "--"*) ]]; then
	# 			tokens="${tokens}$2 $3 "
	# 			shift 2
	# 	 	else
	# 	 		break
	#  		fi
	# 	done
	else
		printf "ERROR: Unknown parameter: $1!\n"
		exit 1		
	fi
	shift
done

if [ "${readable_name}" == "" ]; then
	printf "Need to specifiy readabile_name for this processing run!\n"
	exit 1
else
	readable_name="--readable_name ${readable_name}"
fi

printf "Running: ${cmdline}\n"

# Ensure that output exists
[ -e ${output_dir} ] || mkdir -p ${output_dir}

# Stats are written to path ${output_dir}/basename(${config_path}) without the suffix
stats_dir_name=`basename ${config_path} | sed -s "s/\.yaml//"`
stats_dir_path="${output_dir}/${stats_dir_name}"
[ -e ${stats_dir_path} ] || mkdir -p ${stats_dir_path}

output_dir="--output_dir ${output_dir}"
config_path="--config_path ${config_path}"
source_name="--source_name ${source_name}"

if [ "${source_ref_paths}" != "" ]; then
	# source_ref_paths="--source_ref_paths ${configs_dir}/CC_400M-1x.json"
	source_ref_paths="--source_ref_paths ${source_ref_paths}"
fi

if [ "${use_local_shards}" == "n" ]; then
	shard_list_file=""
else
	# Get the file of all shard paths

	if [ "${num_shards}" != "" ]; then num_shards=" --num_shards ${num_shards}"; fi
	if [ "${start_shard}" != "" ]; then start_shard=" --start_shard ${start_shard}"; fi

	shard_list_file="--shard_list_file ${local_shards_list}${num_shards}${start_shard}"
fi

if [ "${raw_data_dirpath}" != "" ]; then
	raw_data_dirpath="--raw_data_dirpath ${raw_data_dirpath}"
fi

# Run DCLM install status
${scripts_dir}/check_dclm.sh ${force_dclm_install}

# Check if local ray cluster is running
${scripts_dir}/ray_init.sh

# NLTK has deprecated punkt in favour of punkt_tab but in
# baseline/mappers/core_utils.py at line 58 only punkt is downloaded
#    nltk.download('punkt')
# need to ensure punkt_tab is loaded so do this explicitly here.
python3 ${scripts_dir}/init/init_punkt.py

# Make sure path to untokenised exists
untok_path=exp_data/datasets/untokenized
[ -e ${untok_path} ] || mkdir -p ${untok_path}

flags="${source_ref_paths} ${raw_data_dirpath} ${shard_list_file} ${readable_name} ${output_dir} ${config_path} ${source_name} ${overwrite}"

printf "Running: python3 ray_processing/process.py ${flags}; at: ${dt}\n"
python3 ray_processing/process.py ${flags}

dt=`date +%Y%m%d_%H%M%S`
printf "completed ray_processing/process.py at: ${dt}\n"