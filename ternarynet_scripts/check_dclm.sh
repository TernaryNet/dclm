#!/bin/bash

function maybe_patch_file {
	patch_label=$1
	patch_target=$2
	patch_src=$3
	printf "Checking ${patch_target} for patch_label: ${patch_label}..."
	grep "${patch_label}" ${patch_target} > /dev/null
	if [ $? -eq 0 ]; then
		printf "already patched\n"
	else
		printf "patching ${patch_target}\n"
		cp -f ${patch_target} ${patch_src}.orig
		cp -f ${patch_src} ${patch_target}
	fi
}

scripts_dir=/app/dclm/ternarynet_scripts

if [ $# -gt 0 ]; then
	force_dclm_install=$1
else
	force_dclm_install=n
fi

# Make sure git commands don't fail
git config --global --add safe.directory .

# Check that branch of DCLM package has been install
do_dclm_install=n
DCLM_BRANCH_INSTALLED=./.dclm_branch_installed
if [ "${force_dclm_install}" == "y" ]; then
	do_dclm_install=y
else
	python3 ${scripts_dir}/init/init_dclm.py
	if [ $? -ne 0 ]; then
		do_dclm_install=y
	elif [ -e ${DCLM_BRANCH_INSTALLED} ]; then
		installed_hash=`cat ${DCLM_BRANCH_INSTALLED}`
		current_hash=`git rev-parse HEAD`
		if [ "${installed_hash}" != "${current_hash}" ]; then
			do_dclm_install=y
		fi
	else
		do_dclm_install=y
	fi
fi

if [ "${do_dclm_install}" == "y" ]; then
	printf "Installing DCLM ...\n"
	diff requirements.txt ../dclm_main/requirements.txt
	if [ $? -ne 0 ]; then
		pip install -r requirements.txt
	fi
	python3 setup.py install
	current_hash=`git rev-parse HEAD`
	echo ${current_hash} > ${DCLM_BRANCH_INSTALLED}
	printf "Installed DCLM with hash: ${current_hash}\n"
fi


# Patch bugs in:
# - /usr/local/lib/python3.10/site-packages/open_lm/datapreprocess/ray/tokenize_shuffle.py
# - /usr/local/lib/python3.10/site-packages/open_lm/data.py

patch_label="PATCHED by BF 20250828"
patch_target=/usr/local/lib/python3.10/site-packages/open_lm/datapreprocess/ray/tokenize_shuffle.py
patch_src=${scripts_dir}/patched_files/open_lm/tokenize_shuffle.py
maybe_patch_file "${patch_label}" ${patch_target} ${patch_src}

patch_label="PATCHED by BF 20250828"
patch_target=/usr/local/lib/python3.10/site-packages/open_lm/data.py
patch_src=${scripts_dir}/patched_files/open_lm/data.py
maybe_patch_file "${patch_label}" ${patch_target} ${patch_src}


# And record the commit # that is being used
git_commit=`git rev-parse HEAD`
printf "Branch Commit: ${git_commit}\n"

