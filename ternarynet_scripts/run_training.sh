#!/bin/bash
# Usage:
# /scripts/run_training.sh --data_config ./exp_data/datasets/tokenized/test_dataset_20250825_1.json --num_gpus 1 --num_checkpoints 2 -- --workers 1 > /results/training/run_training_20250826.log 2>&1 & tail -f /results/training/run_training_20250826.log
# /scripts/run_training.sh --data_config exp_data/datasets/tokenized/test_dataset_all_20250829.json --num_gpus 2 --num_checkpoints 20 --multiple_data_passes -- --workers 2 > /results/training/run_training_20250901.log 2>&1 & tail -f /results/training/run_training_20250901.log

cmdline=$*

scripts_dir=/app/dclm/ternarynet_scripts
configs_dir=/app/dclm/ternarynet_configs
training_dir=/results/training

# Flags
num_gpus=""
scale=411m_1x_no_fsdp    # One of [1b_1x_fast, 3b_1x_fast_3e-3_lr_1e-4_zloss, 411m_1x, 7b_1x_fast_2e-3_lr_5e-6_zloss 7b_2x_fast_2e-3_lr_5e-6_zloss]
data_config=""           # data-config is dataset in exp_data: exp_data/datasets/tokenized (include path and .json)
log_dir_name="train_20250826_1.log" # logs is where you want local logs to be written
attn_name="torch_attn"   # specifies the attention implementation (torch_attn recommended)

# Optional flags
remote_sync_s3_bucket=""  # where the checkpoints are written to on s3
report_to_wandb=""        # logs to wandb
num_checkpoints=""        # sets number of checkpoints to save, best effort and may not be actually this number
multiple_data_passes=""   # enables training on multiple epochs for the dataset; you may need to adjust
                          # num-checkpoints if the dataset is too small and does not contain enough files to
                          # properly split across gpus/workers/checkpoints.
                          # Number of passes depends on number of tokens set in scale config.
                          # This should be an integer multiple of the tokens available in the dataset.
acc=""                    # sets gradient accumulation, which is automatically specified by the scale; however
                          # you may want to manually adjust based on resources available
torchcompile=""           # uses torchcompile to speed up training, and is available for scales that include "fast"

force_train_num_samples="" # Overide the calculated number of tokens seen which is based on tokens in the dataset // number of checkpoints

#debug="--standalone --nnodes 1"

passthru=""

while [ $# -gt 0 ]; do
	if [ "$1" == "--scale" ]; then scale="$2"; shift
	elif [ "$1" == "--num_gpus" ]; then num_gpus="$2"; shift
	elif [ "$1" == "--training_dir" ]; then training_dir="$2"; shift
	elif [ "$1" == "--data_config" ]; then data_config="$2"; shift
	elif [ "$1" == "--log_dir_name" ]; then log_dir_name="$2"; shift
	elif [ "$1" == "--attn_name" ]; then attn_name="$2"; shift
	elif [ "$1" == "--remote_sync_s3_bucket" ]; then remote_sync_s3_bucket="$2"; shift
	elif [ "$1" == "--num_checkpoints" ]; then num_checkpoints="$2"; shift
	elif [ "$1" == "--force_train_num_samples" ]; then force_train_num_samples="--force_train_num_samples $2"; shift
	elif [ "$1" == "--acc" ]; then acc="$2"; shift
	elif [ "$1" == "--report_to_wandb" ]; then report_to_wandb="--report-to-wandb"
	elif [ "$1" == "--multiple_data_passes" ]; then multiple_data_passes="--multiple-data-passes"
	elif [ "$1" == "--torchcompile" ]; then torchcompile="--torchcompile"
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

if [ "${data_config}" == "" ]; then
	printf "Need to specifiy --data_config for this processing run!\n"
	exit 1
fi

printf "Running: ${cmdline}\n"

# Ensure that training dir exists
[ -e ${training_dir} ] || mkdir -p ${training_dir}

# Run DCLM install status
${scripts_dir}/check_dclm.sh ${force_dclm_install}

training_module=training.train
if [ "${num_gpus}" != "" ]; then num_gpus="--nproc-per-node ${num_gpus}"; fi
scale="--scale ${scale}"
data_config="--data-config ${data_config}"
log_dir="--logs ${training_dir}/${log_dir_name}"
attn_name="--attn-name ${attn_name}"

flags="${scale} ${data_config} ${log_dir} ${attn_name}"

if [ "${remote_sync_s3_bucket}" != "" ]; then remote_sync="--remote-sync ${remote_sync_s3_bucket}"; fi
if [ "${num_checkpoints}" != "" ]; then num_checkpoints="--num-checkpoints ${num_checkpoints}"; fi
if [ "${acc}" != "" ]; then acc="--acc ${acc}"; fi

oflags="${remote_sync_s3_bucket} ${report_to_wandb} ${num_checkpoints} ${multiple_data_passes} ${acc} ${torchcompile} ${force_train_num_samples}"

printf "Running: torchrun ${debug} ${num_gpus} -m ${training_module} -- ${flags} ${oflags} ${passthru}\n"
torchrun ${debug} ${num_gpus} -m ${training_module} -- ${flags} ${oflags} ${passthru}
