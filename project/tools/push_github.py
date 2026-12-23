"""Push project to GitHub via REST API and trigger/run the BAR build workflow.

Usage:
    python project/tools/push_github.py --token-file E:/bb10/projects/ximalaya/.tools/token.txt
"""
import argparse
import base64
import json
import os
import shutil
import sys
import time
import urllib.error
import urllib.request
import zipfile

API = "https://api.github.com"

SKIP_DIRS = {"__pycache__", "fixtures", "build", "recovery", ".git"}
SKIP_EXTS = {".pyc", ".zip", ".bar"}


def api(method, path, token, payload=None, raw=False):
    url = API + path
    data = None
    headers = {
        "Accept": "application/vnd.github+json",
        "Authorization": "Bearer " + token,
        "X-GitHub-Api-Version": "2022-11-28",
        "User-Agent": "bb10-epub-builder",
    }
    if payload is not None:
        data = json.dumps(payload).encode("utf-8")
        headers["Content-Type"] = "application/json"
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=90) as r:
            body = r.read()
            if raw:
                return body, r.status
            return json.loads(body.decode("utf-8")) if body else {}, r.status
    except urllib.error.HTTPError as e:
        msg = e.read().decode("utf-8", "replace")
        raise RuntimeError("GitHub API %s %s -> %d: %s" % (method, path, e.code, msg[:400]))


def collect_files(root):
    files = []
    wf = os.path.join(root, ".github", "workflows", "build-bar.yml")
    if os.path.isfile(wf):
        files.append(wf)
    proj = os.path.join(root, "project")
    for dirpath, dirnames, filenames in os.walk(proj):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
        for fn in filenames:
            if os.path.splitext(fn)[1].lower() in SKIP_EXTS:
                continue
            files.append(os.path.join(dirpath, fn))
    return sorted(files)


def push_commit(repo, token, root, files, message):
    existing = None
    try:
        ref, _ = api("GET", "/repos/%s/git/ref/heads/main" % repo, token)
        existing = ref["object"]["sha"]
    except RuntimeError as e:
        if "404" not in str(e):
            raise

    base_tree = None
    parents = []
    if existing:
        commit, _ = api("GET", "/repos/%s/git/commits/%s" % (repo, existing), token)
        base_tree = commit["tree"]["sha"]
        parents = [existing]

    tree = []
    total_bytes = 0
    for i, path in enumerate(files, 1):
        rel = os.path.relpath(path, root).replace("\\", "/")
        content = open(path, "rb").read()
        total_bytes += len(content)
        blob, _ = api("POST", "/repos/%s/git/blobs" % repo, token,
                      {"content": base64.b64encode(content).decode("ascii"), "encoding": "base64"})
        tree.append({"path": rel, "mode": "100644", "type": "blob", "sha": blob["sha"]})
        if i % 50 == 0 or i == len(files):
            print("  uploaded %d/%d files (%d KB)" % (i, len(files), total_bytes // 1024), flush=True)

    payload = {"tree": tree}
    if base_tree:
        payload["base_tree"] = base_tree
    new_tree, _ = api("POST", "/repos/%s/git/trees" % repo, token, payload)
    new_commit, _ = api("POST", "/repos/%s/git/commits" % repo, token,
                        {"message": message, "tree": new_tree["sha"], "parents": parents})
    if existing:
        api("PATCH", "/repos/%s/git/refs/heads/main" % repo, token,
            {"sha": new_commit["sha"], "force": False})
    else:
        api("POST", "/repos/%s/git/refs" % repo, token,
            {"ref": "refs/heads/main", "sha": new_commit["sha"]})
    print("Commit %s pushed with %d files (%d KB)" %
          (new_commit["sha"][:10], len(files), total_bytes // 1024), flush=True)
    return new_commit["sha"]


def trigger_and_wait(repo, token, wait=True, timeout=900):
    api("POST", "/repos/%s/actions/workflows/build-bar.yml/dispatches" % repo, token, {"ref": "main"})
    print("workflow_dispatch triggered", flush=True)
    if not wait:
        return None
    start = time.time()
    seen_id = None
    while time.time() - start < timeout:
        runs, _ = api("GET", "/repos/%s/actions/runs?event=workflow_dispatch&per_page=5" % repo, token)
        run = runs["workflow_runs"][0]
        if seen_id is None:
            seen_id = run["id"]
        if run["id"] == seen_id and run.get("status") == "completed":
            print("Run %s concluded: %s" % (run["id"], run["conclusion"]), flush=True)
            return run
        print("  run %s status=%s" % (run["id"], run.get("status")), flush=True)
        time.sleep(15)
    raise RuntimeError("timed out waiting for workflow run")


def download_artifact(repo, token, run_id, out_dir):
    arts, _ = api("GET", "/repos/%s/actions/runs/%d/artifacts" % (repo, run_id), token)
    for a in arts.get("artifacts", []):
        print("Artifact:", a["name"], a["size_in_bytes"], "bytes", flush=True)
        if a["name"] != "Reader10Pro-epub-bar":
            continue
        body, _ = api("GET", "/repos/%s/actions/artifacts/%d/zip" % (repo, a["id"]), token, raw=True)
        os.makedirs(out_dir, exist_ok=True)
        zpath = os.path.join(out_dir, "Reader10Pro-epub-bar.zip")
        open(zpath, "wb").write(body)
        with zipfile.ZipFile(zpath) as z:
            z.extractall(out_dir)
            print("Extracted:", z.namelist(), "to", out_dir, flush=True)
        return zpath
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default="dengpanchen/--BB10")
    ap.add_argument("--token-file", help="path to file containing GitHub PAT")
    ap.add_argument("--no-dispatch", action="store_true")
    ap.add_argument("--wait", action="store_true", help="wait for workflow and download artifact")
    args = ap.parse_args()

    token = os.environ.get("GITHUB_TOKEN", "").strip()
    if not token and args.token_file:
        token = open(args.token_file, "r", encoding="utf-8-sig").read().strip()
    if not token:
        raise SystemExit("No GitHub token: set GITHUB_TOKEN or --token-file")
    root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    files = collect_files(root)
    print("Repo: %s | files to push: %d" % (args.repo, len(files)), flush=True)
    push_commit(args.repo, token, root, files, "Add EPUB reader source and GitHub Actions BAR build")
    if not args.no_dispatch:
        run = trigger_and_wait(args.repo, token, wait=args.wait)
        if args.wait:
            if run.get("conclusion") != "success":
                raise SystemExit("Workflow failed: " + str(run.get("conclusion")))
            download_artifact(args.repo, token, run["id"], os.path.join(root, "build"))


if __name__ == "__main__":
    main()
