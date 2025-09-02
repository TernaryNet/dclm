#!/usr/bin/env python3

import os
import sys
import tarfile
from pathlib import Path

def count_json_files_in_tar(tar_path):
    """Count .json files in a tar file."""
    json_count = 0
    try:
        with tarfile.open(tar_path, 'r') as tar:
            for member in tar.getmembers():
                if member.isfile() and (member.name.endswith('.json') or member.name.endswith('.json.gz')):
                    json_count += 1
    except Exception as e:
        print(f"Error reading {tar_path}: {e}")
    return json_count

def main():
    if len(sys.argv) != 2:
        print("Usage: count_json_in_tars.py <dir_path>")
        sys.exit(1)

    target_dir = sys.argv[1]
    
    if not os.path.exists(target_dir):
        print(f"Directory {target_dir} does not exist")
        return
    
    tar_files = list(Path(target_dir).glob("*.tar*"))
    
    if not tar_files:
        print(f"No .tar files found in {target_dir}")
        return
    
    total_json_files = 0
    
    print(f"Found {len(tar_files)} tar files:")
    print("-" * 50)
    
    for tar_file in sorted(tar_files):
        json_count = count_json_files_in_tar(tar_file)
        total_json_files += json_count
        print(f"{tar_file.name}: {json_count} JSON files")
    
    print("-" * 50)
    print(f"Total JSON files across all tar files: {total_json_files}")

if __name__ == "__main__":
    main()