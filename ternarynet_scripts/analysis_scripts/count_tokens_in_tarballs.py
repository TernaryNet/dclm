#!/usr/bin/env python3

import os
import sys
import json
import gzip
import tarfile
import argparse
from pathlib import Path
from collections import defaultdict

def count_tokens_in_file(file_path):
    try:
        with open(file_path, 'r') as f:
            tokens = json.load(f)
        return len(tokens) if isinstance(tokens, list) else 0
    except:
        return 0

def count_tokens_in_json(json_data):
    """Count tokens in JSON data. Assumes 'tokens' field exists."""
    try:
        if isinstance(json_data, dict):
            if 'tokens' in json_data:
                return len(json_data['tokens']) if isinstance(json_data['tokens'], list) else 0
            elif 'text' in json_data:
                # Rough approximation: split by whitespace
                return len(json_data['text'].split()) if isinstance(json_data['text'], str) else 0
        elif isinstance(json_data, list):
            # If it's a list of objects, sum tokens from all
            total = 0
            for item in json_data:
                total += count_tokens_in_json(item)
            return total
    except Exception as e:
        print(f"Error counting tokens: {e}")
    return 0

def process_json_gz_file(tar, member):
    """Process a single .json.gz file from tarball."""
    try:
        # Extract the file data
        file_data = tar.extractfile(member).read()
        
        # Decompress gzip data
        json_data = gzip.decompress(file_data)
        
        # Parse JSON
        tokens = json.loads(json_data.decode('utf-8'))
        
        # Count tokens
        #return count_tokens_in_json(parsed_json)
        return len(tokens) if isinstance(tokens, list) else 0

    except Exception as e:
        print(f"Error processing {member.name}: {e}")
        return 0

def process_tarball(tar_path):
    """Process all .json.gz files in a tarball."""
    json_gz_count = 0
    total_tokens = 0
    
    try:
        with tarfile.open(tar_path, 'r') as tar:
            for member in tar.getmembers():
                if member.isfile() and member.name.endswith('.json.gz'):
                    json_gz_count += 1
                    tokens = process_json_gz_file(tar, member)
                    total_tokens += tokens
                    
    except Exception as e:
        print(f"Error reading tarball {tar_path}: {e}")
    
    return json_gz_count, total_tokens

def main():
    parser = argparse.ArgumentParser(description='Count tokens in .json.gz files within tarballs')
    parser.add_argument('-d', '--dir', help='Directory containing tarballs')
    parser.add_argument('--pattern', default='*.tar', help='Pattern to match tarball files (default: *.tar)')
    
    args = parser.parse_args()
    
    target_dir = Path(args.dir)
    
    if not target_dir.exists():
        print(f"Directory {target_dir} does not exist")
        return 1
    
    if not target_dir.is_dir():
        print(f"{target_dir} is not a directory")
        return 1
    
    # Find all tarball files
    tar_files = list(target_dir.glob(args.pattern))
    
    if not tar_files:
        print(f"No tarball files found in {target_dir} matching pattern '{args.pattern}'")
        return 1
    
    print(f"Found {len(tar_files)} tarball files in {target_dir}")
    print("=" * 80)
    
    total_json_gz_files = 0
    total_tokens_all = 0
    results = {}
    
    for tar_file in sorted(tar_files):
        print(f"Processing: {tar_file.name}")
        json_gz_count, total_tokens = process_tarball(tar_file)
        
        results[tar_file.name] = {
            'json_gz_files': json_gz_count,
            'total_tokens': total_tokens
        }
        
        total_json_gz_files += json_gz_count
        total_tokens_all += total_tokens
        
        print(f"  - {json_gz_count:,} .json.gz files")
        print(f"  - {total_tokens:,} total tokens")
        print()
    
    print("=" * 80)
    print("SUMMARY:")
    print("-" * 40)
    
    for filename, data in results.items():
        print(f"{filename}:")
        print(f"  {data['json_gz_files']:,} files, {data['total_tokens']:,} tokens")
    
    print("-" * 40)
    print(f"TOTAL: {total_json_gz_files:,} .json.gz files")
    print(f"TOTAL: {total_tokens_all:,} tokens")
    
    return 0

if __name__ == "__main__":
    sys.exit(main())