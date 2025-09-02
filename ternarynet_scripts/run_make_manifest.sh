#!/bin/bash
# Usage:
# /scripts/run_make_manifest.sh

cmdline=$*
dt=`date +%Y%m%d_%H%M%S`

results_dir=/results
data_dir=${results_dir}/test_all/dataset_prepared
tmp_dir=${results_dir}/wds_tmp
manifest_filename=manifest.jsonl

while [ $# -gt 0 ]; do
	if [ "$1" == "--data_dir" ]; then data_dir="$2"; shift
	elif [ "$1" == "--tmp_dir" ]; then tmp_dir="$2"; shift
	elif [ "$1" == "--manifest_filename" ]; then manifest_filename="$2"; shift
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

printf "Running: ${cmdline}\n"

data_dir="--data-dir ${data_dir}"
tmp_dir="--tmp-dir ${tmp_dir}"
manifest_filename="--manifest-filename ${manifest_filename}"


flags="${data_dir} ${tmp_dir} ${manifest_filename} ${passthru}"

make_wds_manifest=/usr/local/lib/python3.10/site-packages/open_lm/utils/make_wds_manifest.py

printf "Running: python3 ${make_wds_manifest} ${flags}; at: ${dt}\n"
python3 ${make_wds_manifest} ${flags}

dt=`date +%Y%m%d_%H%M%S`
printf "Completed: ${make_wds_manifest} at: ${dt}\n"
