#!/usr/bin/env python3
"""
Script to check all .json.gz files inside tarballs in /results/tests1/dataset_prepared_128
and report any that don't have "fname" keys when processed through webdataset.
"""

import os
import tarfile
import gzip
import json
import sys
from pathlib import Path

def check_tarball_contents(dataset_dir):
    """Check all tarballs in the dataset directory for proper fname keys."""
    
    dataset_path = Path(dataset_dir)
    if not dataset_path.exists():
        print(f"Error: Directory {dataset_dir} does not exist")
        return False
    
    # Find all tar files
    tar_files = list(dataset_path.glob("*.tar"))
    if not tar_files:
        print(f"No .tar files found in {dataset_dir}")
        return False
    
    print(f"Found {len(tar_files)} tar files to check")
    print("=" * 60)
    
    issues_found = False
    total_files_checked = 0
    
    for tar_path in sorted(tar_files):
        print(f"\nChecking {tar_path.name}...")
        
        try:
            with tarfile.open(tar_path, 'r') as tar:
                # Get all members that are .json.gz files
                json_gz_members = [m for m in tar.getmembers() if m.name.endswith('.json.gz')]
                
                if not json_gz_members:
                    print(f"  No .json.gz files found in {tar_path.name}")
                    continue
                
                print(f"  Found {len(json_gz_members)} .json.gz files")
                
                for member in json_gz_members:
                    total_files_checked += 1
                    
                    # Extract and check the file
                    try:
                        # Extract the file content
                        file_obj = tar.extractfile(member)
                        if file_obj is None:
                            print(f"  ERROR: Could not extract {member.name}")
                            issues_found = True
                            continue
                        
                        # Decompress gzip content
                        compressed_data = file_obj.read()
                        decompressed_data = gzip.decompress(compressed_data)
                        
                        # Parse as JSON
                        try:
                            data = json.loads(decompressed_data.decode('utf-8'))
                        except json.JSONDecodeError as e:
                            print(f"  ERROR: Invalid JSON in {member.name}: {e}")
                            issues_found = True
                            continue
                        
                        # Check if it's a dict and has required keys
                        if not isinstance(data, (dict, list)):
                            print(f"  ERROR: {member.name} contains {type(data)}, expected dict or list")
                            issues_found = True
                            continue
                        
                        # If it's a list, check first element
                        if isinstance(data, list):
                            if len(data) == 0:
                                print(f"  ERROR: {member.name} contains empty list")
                                issues_found = True
                                continue
                            if len(data) != 2049:
                                print(f"  ERROR: {member.name} does not contains 2049 elements")
                                issues_found = True
                                continue
                            # For webdataset, we expect tokenized data (list of integers)
                            # print(f"  OK: {member.name} contains list of {len(data)} elements")
                        else:
                            # If it's a dict, check for fname key
                            if 'fname' not in data:
                                print(f"  ERROR: {member.name} missing 'fname' key. Keys: {list(data.keys())}")
                                issues_found = True
                            else:
                                print(f"  OK: {member.name} has 'fname' key: {data['fname']}")
                    
                    except Exception as e:
                        print(f"  ERROR processing {member.name}: {e}")
                        issues_found = True
        
        except Exception as e:
            print(f"ERROR opening {tar_path}: {e}")
            issues_found = True
    
    print("\n" + "=" * 60)
    print(f"Total files checked: {total_files_checked}")
    
    if issues_found:
        print("❌ ISSUES FOUND - Some files have problems")
        return False
    else:
        print("✅ ALL FILES OK - No issues found")
        return True

def main():
    if len(sys.argv) != 2:
        print(f"USAGE: check_tarball_contents.py <dir>")
        sys.exit(1)

    dataset_dir = sys.argv[1]
    
    print("Checking tarball contents for webdataset compatibility...")
    print(f"Dataset directory: {dataset_dir}")
    
    success = check_tarball_contents(dataset_dir)
    sys.exit(0 if success else 1)

if __name__ == "__main__":
    main()