#!/usr/bin/env python3
"""
Download home header icons from Figma (Club App 2.5–3.0) and save to assets/icons/.

Requires: FIGMA_ACCESS_TOKEN in environment.
  Get a token from: Figma → Settings → Account → Personal access tokens

Usage:
  export FIGMA_ACCESS_TOKEN=your_token
  python3 scripts/download_figma_header_icons.py

Or from repo root:
  FIGMA_ACCESS_TOKEN=your_token python3 wtlc/scripts/download_figma_header_icons.py
"""

import json
import os
import re
import sys
import urllib.error
import urllib.parse
import urllib.request

# Figma Club App 2.5–3.0, home header node (from URL node-id=2252-3039)
FILE_KEY = "e4xDnPQbUtuC2z1RLI7QAt"
HEADER_NODE_ID = "2252:3039"
OUTPUT_DIR = "assets/icons"


def sanitize_filename(name: str) -> str:
    """Turn Figma node name into a safe filename (e.g. 'Menu Icon' -> 'menu_icon.svg')."""
    base = re.sub(r"[^\w\s-]", "", name).strip().lower()
    base = re.sub(r"[-\s]+", "_", base) or "icon"
    return f"{base}.svg" if not base.endswith(".svg") else base


def main() -> int:
    token = os.environ.get("FIGMA_ACCESS_TOKEN")
    if not token:
        print("Error: FIGMA_ACCESS_TOKEN is not set.", file=sys.stderr)
        print("Get a token from Figma → Settings → Account → Personal access tokens", file=sys.stderr)
        return 1

    script_dir = os.path.dirname(os.path.abspath(__file__))
    repo_root = os.path.dirname(script_dir)
    os.chdir(repo_root)

    out_dir = os.path.join(repo_root, OUTPUT_DIR)
    os.makedirs(out_dir, exist_ok=True)

    # 1) Get header node and its children
    nodes_url = (
        f"https://api.figma.com/v1/files/{FILE_KEY}/nodes"
        f"?ids={urllib.parse.quote(HEADER_NODE_ID)}&depth=2"
    )
    req = urllib.request.Request(nodes_url, headers={"X-Figma-Token": token})
    try:
        with urllib.request.urlopen(req) as resp:
            nodes_data = json.load(resp)
    except urllib.error.HTTPError as e:
        print(f"Figma API error (nodes): {e.code} {e.reason}", file=sys.stderr)
        if e.code == 403:
            print("Check that FIGMA_ACCESS_TOKEN has access to this file.", file=sys.stderr)
        return 1

    # Parse response: nodes.document.{nodeId}.document.children
    doc = nodes_data.get("nodes", {}).get(HEADER_NODE_ID, {}).get("document", {})
    children = doc.get("children", [])
    if not children:
        print("No children found under header node. Exporting header frame as one SVG.", file=sys.stderr)
        node_ids = [HEADER_NODE_ID]
        names_by_id = {HEADER_NODE_ID: "header"}
    else:
        node_ids = [c["id"] for c in children]
        names_by_id = {c["id"]: c.get("name", "icon") for c in children}

    # 2) Get image export URLs
    ids_param = ",".join(urllib.parse.quote(nid) for nid in node_ids)
    images_url = f"https://api.figma.com/v1/images/{FILE_KEY}?ids={ids_param}&format=svg"
    req = urllib.request.Request(images_url, headers={"X-Figma-Token": token})
    try:
        with urllib.request.urlopen(req) as resp:
            images_data = json.load(resp)
    except urllib.error.HTTPError as e:
        print(f"Figma API error (images): {e.code} {e.reason}", file=sys.stderr)
        return 1

    images = images_data.get("images", {})
    if not images:
        print("No image URLs returned.", file=sys.stderr)
        return 1

    # 3) Download each SVG and save to assets/icons/
    for nid, url in images.items():
        if not url:
            continue
        name = names_by_id.get(nid, nid.replace(":", "_"))
        filename = sanitize_filename(name)
        filepath = os.path.join(out_dir, filename)
        try:
            with urllib.request.urlopen(url) as resp:
                svg = resp.read().decode("utf-8")
        except Exception as e:
            print(f"Failed to download {filename}: {e}", file=sys.stderr)
            continue
        with open(filepath, "w", encoding="utf-8") as f:
            f.write(svg)
        print(f"Saved: {OUTPUT_DIR}/{filename}")

    return 0


if __name__ == "__main__":
    sys.exit(main())
