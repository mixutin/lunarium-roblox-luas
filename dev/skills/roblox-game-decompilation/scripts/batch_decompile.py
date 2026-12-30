#!/usr/bin/env python3
"""Batch-decompile Luau bytecode dumps (base64 .b64 files) with lua.expert.

Usage:
  python dev/tools/batch_decompile.py --workspace "C:/.../Volt/workspace" --out "C:/.../decompiled"

Reads every kfa_<name>.b64 (or --prefix) file from the Volt workspace folder,
decodes it to <name>.luac, POSTs the bytecode to https://api.lua.expert/decompile
and writes readable Luau to <out>/<name>.luau.

Only use this on scripts you are authorised to inspect. The decompiled output is
for learning and interoperability research; do not redistribute other people's
game code. See dev/docs/decompiling.md for the full workflow.
"""
import argparse
import base64
import glob
import os
import sys
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed

API = "https://api.lua.expert/decompile"


def decompile_one(b64_path: str, out_dir: str, timeout: int = 180):
    base = os.path.basename(b64_path)
    name = os.path.splitext(base)[0]
    src_name = name
    if src_name.startswith("kfa_"):
        src_name = src_name[4:]
    out_path = os.path.join(out_dir, src_name + ".luau")
    if os.path.exists(out_path) and os.path.getsize(out_path) > 20:
        return src_name, "skip", os.path.getsize(out_path)
    try:
        data = base64.b64decode(open(b64_path, "r", encoding="utf-8").read().strip())
        with open(os.path.join(out_dir, src_name + ".luac"), "wb") as f:
            f.write(data)
        req = urllib.request.Request(
            API,
            data=base64.b64encode(data),
            headers={"Content-Type": "text/plain", "User-Agent": "lunarium-dev-tools/1.0"},
        )
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            source = resp.read().decode("utf-8", "replace")
        with open(out_path, "w", encoding="utf-8") as f:
            f.write(source)
        return src_name, "ok", len(source)
    except Exception as exc:  # noqa: BLE001 - report and continue with other files
        return src_name, f"error: {type(exc).__name__}: {str(exc)[:140]}", 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--workspace", default=r"C:\Users\lollygags\AppData\Local\Volt\workspace",
                        help="Folder containing Volt writefile output (.b64 files)")
    parser.add_argument("--out", default=r"C:\Users\lollygags\AppData\Local\Temp\kfa_src",
                        help="Folder for decompiled .luau files")
    parser.add_argument("--prefix", default="kfa_", help="Prefix used by volt_dump_scripts.luau")
    parser.add_argument("--workers", type=int, default=4, help="Parallel API requests")
    parser.add_argument("--timeout", type=int, default=180, help="Per-file API timeout in seconds")
    args = parser.parse_args()

    os.makedirs(args.out, exist_ok=True)
    files = sorted(glob.glob(os.path.join(args.workspace, args.prefix + "*.b64")))
    if not files:
        print(f"No {args.prefix}*.b64 files found in {args.workspace}")
        return 1
    print(f"Decompiling {len(files)} file(s) -> {args.out}")
    started = time.time()
    with ThreadPoolExecutor(max_workers=args.workers) as pool:
        futures = {pool.submit(decompile_one, path, args.out, args.timeout): path for path in files}
        for fut in as_completed(futures):
            name, status, size = fut.result()
            print(f"{name}: {status} ({size})", flush=True)
    print(f"Done in {time.time() - started:.1f}s")
    return 0


if __name__ == "__main__":
    sys.exit(main())
