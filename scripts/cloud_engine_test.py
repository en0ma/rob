"""Save a test-only place version and run explicit engine checks via Open Cloud."""
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

BASE = "https://apis.roblox.com"
OUT = Path("build/engine-results")
MARKER = "ROB_ENGINE_PASS"


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def request(path, key, data=None, content_type="application/json"):
    if not path.startswith("/") or path.startswith("//"):
        raise ValueError("Invalid API path")
    req = urllib.request.Request(BASE + path, data=data, headers={
        "x-api-key": key, "Content-Type": content_type,
    })
    try:
        with urllib.request.build_opener(NoRedirect).open(req, timeout=45) as res:
            return json.load(res)
    except urllib.error.HTTPError as exc:
        # Never print headers or arbitrary server error bodies.
        raise RuntimeError(f"Roblox API HTTP {exc.code}") from None


def write(name, value):
    (OUT / name).write_text(json.dumps(value, indent=2) + "\n", encoding="utf-8")


def positive(value):
    if not re.fullmatch(r"[1-9][0-9]*", str(value)):
        raise ValueError("Expected positive numeric ID/version")
    return str(value)


def run(place_file, script_file):
    OUT.mkdir(parents=True, exist_ok=True)
    key = os.environ["ROBLOX_API_KEY"]
    if not key:
        raise ValueError("Missing API key")
    universe = positive(os.environ["ROBLOX_TEST_UNIVERSE_ID"])
    place = positive(os.environ["ROBLOX_TEST_PLACE_ID"])
    upload = f"/universes/v1/{universe}/places/{place}/versions?versionType=Saved"
    saved = request(upload, key, Path(place_file).read_bytes(), "application/xml")
    version = positive(saved["versionNumber"])
    write("version.json", {"universe": universe, "place": place, "version": version,
                           "commit": os.environ.get("GITHUB_SHA"), "published": False})
    print(f"Saved unpublished test version {version}", flush=True)
    prefix = f"universes/{universe}/places/{place}/versions/{version}"
    created = request("/cloud/v2/" + prefix + "/luau-execution-session-tasks", key,
                      json.dumps({"script": Path(script_file).read_text(encoding="utf-8"),
                                  "timeout": "120s"}).encode())
    path = created["path"]
    # Only accept paths scoped to this exact saved version, never external URLs.
    pattern = re.escape(prefix) + r"/(?:luau-execution-sessions/[A-Za-z0-9_-]+/tasks|luau-execution-session-tasks)/[A-Za-z0-9_-]+"
    if not re.fullmatch(pattern, path):
        raise RuntimeError("Unexpected task resource path")
    endpoint = "/cloud/v2/" + path
    deadline = time.monotonic() + 360
    task = created
    while task.get("state") not in {"COMPLETE", "FAILED", "CANCELLED"}:
        if time.monotonic() >= deadline:
            raise TimeoutError("Engine task did not finish before deadline")
        time.sleep(5)
        task = request(endpoint, key)
    write("task.json", {k: task[k] for k in ("path", "state", "error", "output") if k in task})
    logs = []
    token = None
    for _ in range(30):
        query = "?" + urllib.parse.urlencode({"pageToken": token}) if token else ""
        page = request(endpoint + "/logs" + query, key)
        logs.extend(page.get("luauExecutionSessionTaskLogs", []))
        token = page.get("nextPageToken")
        if not token:
            break
    write("logs.json", logs)
    if token:
        raise RuntimeError("Engine logs exceeded pagination limit")
    # Prefix output to prevent GitHub workflow command injection.
    for entry in logs:
        for message in entry.get("messages", []):
            for line in str(message).splitlines():
                print("Roblox: " + line)
    if task.get("state") != "COMPLETE":
        raise RuntimeError("Engine execution failed; see task.json and logs.json")
    if MARKER not in task.get("output", {}).get("results", []):
        raise RuntimeError("Engine task completed without expected pass marker")
    print("PASS: exact saved place version passed engine checks")


if __name__ == "__main__":
    try:
        run(*sys.argv[1:])
    except Exception as exc:
        # The request helper does not expose secrets or request headers.
        print("Engine test failed: " + str(exc), file=sys.stderr)
        sys.exit(1)
