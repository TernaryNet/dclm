#!/usr/bin/env python3
import json
import glob
import os

def count_tokens_in_file(file_path):
    try:
        with open(file_path, 'r') as f:
            tokens = json.load(f)
        return len(tokens) if isinstance(tokens, list) else 0
    except:
        return 0

def main():
    json_files = glob.glob("*.json")
    total_tokens = 0
    file_count = 0
    
    print(f"Found {len(json_files)} JSON files")
    print("-" * 50)
    
    for file_path in sorted(json_files):
        token_count = count_tokens_in_file(file_path)
        total_tokens += token_count
        file_count += 1
        print(f"{file_path}: {token_count:,} tokens")
    
    print("-" * 50)
    print(f"Total files: {file_count}")
    print(f"Total tokens: {total_tokens:,}")
    print(f"Average tokens per file: {total_tokens/file_count:,.1f}")

if __name__ == "__main__":
    main()