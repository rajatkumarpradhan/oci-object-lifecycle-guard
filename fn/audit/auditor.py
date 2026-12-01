"""Lifecycle auditor for OCI Functions (dependency-free).

Validates an Object Storage create-object event, classifies the object against
the lifecycle policy bounds (archive after N days, expire versions after M
days), and formats a finding for the ONS topic. Runs offline: no OCI SDK, so
unit tests need no cloud access.
"""

import json
import sys

REQUIRED_FIELDS = ("bucketName", "objectName")
CLASSIFICATIONS = ("tracked", "excluded", "oversized")

MAX_TRACKED_BYTES = 5 * 1024 * 1024 * 1024  # 5 GiB
EXCLUDED_PREFIXES = ("tmp/", ".trash/")


def normalize_event(event):
    """Validate one create-object event and return a normalized dict."""
    if not isinstance(event, dict):
        raise ValueError("event must be a JSON object")
    missing = [f for f in REQUIRED_FIELDS if f not in event]
    if missing:
        raise ValueError("missing fields: %s" % ", ".join(missing))
    size = event.get("sizeBytes", 0)
    if not isinstance(size, (int, float)) or isinstance(size, bool):
        raise ValueError("sizeBytes must be a number")
    if size < 0:
        raise ValueError("sizeBytes cannot be negative")
    name = str(event["objectName"])
    if not name:
        raise ValueError("objectName cannot be empty")
    return {
        "bucket": str(event["bucketName"]),
        "object": name,
        "size_bytes": int(size),
        "content_type": str(event.get("contentType", "")) or "application/octet-stream",
    }


def classify(norm):
    """Classify a normalized event against the lifecycle policy bounds."""
    for prefix in EXCLUDED_PREFIXES:
        if norm["object"].startswith(prefix):
            return "excluded"
    if norm["size_bytes"] > MAX_TRACKED_BYTES:
        return "oversized"
    return "tracked"


def format_finding(norm, classification, archive_after_days, expire_after_days):
    """Human-readable finding for a normalized event + classification."""
    lines = [
        "OCI lifecycle guard finding: %s" % classification,
        "bucket: %s" % norm["bucket"],
        "object: %s (%d bytes, %s)" % (norm["object"], norm["size_bytes"], norm["content_type"]),
    ]
    if classification == "tracked":
        lines.append("policy: archive after %d days, expire versions after %d days"
                     % (archive_after_days, expire_after_days))
    elif classification == "oversized":
        lines.append("policy: object exceeds the tracked size budget; review manually")
    else:
        lines.append("policy: excluded prefix; lifecycle rules do not apply")
    return "\n".join(lines)


def handle(raw, archive_after_days=30, expire_after_days=90):
    """Entry point: raw JSON event -> result dict."""
    try:
        event = json.loads(raw)
    except (TypeError, ValueError):
        return {"ok": False, "error": "invalid JSON"}
    try:
        norm = normalize_event(event)
    except ValueError as exc:
        return {"ok": False, "error": str(exc)}
    classification = classify(norm)
    finding = format_finding(norm, classification, archive_after_days, expire_after_days)
    return {"ok": True, "classification": classification, "finding": finding}


if __name__ == "__main__":
    data = sys.stdin.read()
    print(json.dumps(handle(data), indent=2, sort_keys=True))
