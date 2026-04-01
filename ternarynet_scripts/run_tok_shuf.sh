#!/bin/bash
# Usage:
# /scripts/run_tok_shuf.sh --readable_name test_dataset_20250826_1 --output_dir /results/tests1/dataset_prepared_tmp -- --wds_chunk_size 128 > /results/tok_shuf_20250827_1.log 2>&1
# /scripts/run_tok_shuf.sh --readable_name test_tiny_20250829 --output_dir /results/test_tiny/dataset_prepared_run0 -- --wds_chunk_size 1 > /results/tok_shuf_tiny_20250829_0.log 2>&1

cmdline=$*
dt=`date +%Y%m%d_%H%M%S`

scripts_dir=/app/dclm/ternarynet_scripts
configs_dir=/app/dclm/ternarynet_configs
results_dir=/results
readable_name=""
output_dir="${results_dir}/tests1/dataset_prepared"
ray_spill=${results_dir}/ray_tmp

do_sample=""	# Just get one sample from each crawl
default_dataset_yaml="${configs_dir}/rpj_lm_data.yaml"

source_ref_paths=""
force_dclm_install=n
passthru=""

while [ $# -gt 0 ]; do
	if [ "$1" == "--all_shards" ]; then all_shards="$2"; shift
	elif [ "$1" == "--output_dir" ]; then output_dir="$2"; shift
	elif [ "$1" == "--readable_name" ]; then readable_name="$2"; shift
	elif [ "$1" == "--default_dataset_yaml" ]; then default_dataset_yaml="$2"; shift
	elif [ "$1" == "--ray_spill" ]; then ray_spill="$2"; shift
	elif [ "$1" == "--force_dclm_install" ]; then force_dclm_install=y
	elif [ "$1" == "--do_sample" ]; then do_sample="--do_sample"
	elif [ "$1" == "--source_ref_paths" ]; then
		while [ $# -gt 0 ]; do
			if [[ ("$2" != "--"*) ]]; then
				source_ref_paths="${source_ref_paths} $2"
			 	shift
		 	else
		 		break
	 		fi
		done
	elif [ "$1" == "--" ]; then
		shift
		while [ $# -gt 0 ]; do
			passthru="${passthru} $1"
			shift
		done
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
	if [ "${source_ref_paths}" == "" ]; then
		source_ref_paths="./exp_data/datasets/untokenized/${readable_name}.json"
	fi

	readable_name="--readable_name ${readable_name}"
fi

printf "Running: ${cmdline}\n"

# Ensure that output exists
[ -e ${output_dir} ] || mkdir -p ${output_dir}

output_dir="--output ${output_dir}"


source_ref_paths="--source_ref_paths ${source_ref_paths}"

if [ "${default_dataset_yaml}" != "" ]; then default_dataset_yaml="--default_dataset_yaml ${default_dataset_yaml}"; fi
if [ "${ray_spill}" != "" ]; then ray_spill="--ray_spill_location ${ray_spill}"; fi

# Run DCLM install status
${scripts_dir}/check_dclm.sh ${force_dclm_install}

# Check if local ray cluster is running
${scripts_dir}/ray_init.sh

flags="${source_ref_paths} ${readable_name} ${output_dir} ${do_sample} ${default_dataset_yaml} ${ray_spill} ${passthru}"

printf "Running: python3 ray_processing/tokenize_shuffle.py ${flags}; at: ${dt}\n"
python3 ray_processing/tokenize_shuffle.py ${flags}  

dt=`date +%Y%m%d_%H%M%S`
printf "Completed: ray_processing/tokenize_shuffle.py at: ${dt}\n"
#python ray_processing/tokenize_shuffle.py --source_ref_paths <source_jsons> --readable_name <name> --output <s3_output_dir> --content_key text --do_sample --default_dataset_yaml <mixing_yaml>