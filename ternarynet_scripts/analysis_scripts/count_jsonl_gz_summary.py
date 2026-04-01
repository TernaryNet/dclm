#!/usr/bin/env python3
import os
import glob

def count_jsonl_gz_files_summary(directory):
    pattern = os.path.join(directory, "**/*.jsonl.gz")
    files = glob.glob(pattern, recursive=True)
    
    if not files:
        print(f"No .jsonl.gz files found in {directory}")
        return
    
    total_size = sum(os.path.getsize(f) for f in files)
    file_count = len(files)
    
    print(f"Summary for {directory}:")
    print(f"Total .jsonl.gz files: {file_count:,}")
    print(f"Total size: {total_size:,} bytes ({total_size / (1024**3):.2f} GB)")

if __name__ == "__main__":
    directory = "tests1/orca_local/processed_data"
    count_jsonl_gz_files_summary(directory)