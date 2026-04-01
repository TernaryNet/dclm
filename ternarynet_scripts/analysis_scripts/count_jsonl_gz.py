#!/usr/bin/env python3
import os
import glob
import sys

def count_jsonl_gz_files(directory):
    pattern = os.path.join(directory, "**/*.jsonl.gz")
    files = glob.glob(pattern, recursive=True)
    
    if not files:
        print(f"No .jsonl.gz files found in {directory}")
        return
    
    total_size = 0
    file_count = len(files)
    
    print(f"Found {file_count} .jsonl.gz files in {directory}:")
    print("-" * 60)
    
    for file_path in sorted(files):
        size = os.path.getsize(file_path)
        total_size += size
        rel_path = os.path.relpath(file_path, directory)
        print(f"{rel_path:<40} {size:>15,} bytes")
    
    print("-" * 60)
    print(f"Total files: {file_count}")
    print(f"Total size:  {total_size:,} bytes ({total_size / (1024**3):.2f} GB)")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        printf("Usage: count_jsonl_gz.py <dir>")
        sys.exit(1)

    count_jsonl_gz_files(sys.argv[1])