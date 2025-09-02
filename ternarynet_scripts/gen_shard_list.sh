#!/bin/bash

if [ $# -gt 0 ]; then
	base_dir=$1
else
	base_dir=/datasets/dclm/400m-1x/
fi

if [ $# -gt 1 ]; then
	out_file=$2
else
	out_file=/results/all_shards_list.txt
fi

find ${base_dir} -name "*.jsonl" -o -name "*.jsonl.gz" | sed -s "s;${base_dir};;" | sort > ${out_file}