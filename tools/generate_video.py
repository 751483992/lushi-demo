#!/usr/bin/env python3
import argparse
import json
import os
import pathlib
import sys
import time
import urllib.error
import urllib.parse
import urllib.request


API_BASE = "https://api.openai.com/v1"


def request_json(method: str, path: str, api_key: str, payload: dict | None = None) -> dict:
    url = f"{API_BASE}{path}"
    headers = {
        "Authorization": f"Bearer {api_key}",
    }
    data = None
    if payload is not None:
        headers["Content-Type"] = "application/json"
        data = json.dumps(payload).encode("utf-8")

    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=120) as response:
            body = response.read()
    except urllib.error.HTTPError as exc:
        error_body = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"HTTP {exc.code} for {path}: {error_body}") from exc
    except urllib.error.URLError as exc:
        raise RuntimeError(f"Network error for {path}: {exc}") from exc

    if not body:
        return {}
    return json.loads(body.decode("utf-8"))


def download_file(url: str, api_key: str, target: pathlib.Path) -> None:
    req = urllib.request.Request(
        url,
        headers={"Authorization": f"Bearer {api_key}"},
        method="GET",
    )
    try:
        with urllib.request.urlopen(req, timeout=300) as response:
            data = response.read()
    except urllib.error.HTTPError as exc:
        error_body = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"Download failed: HTTP {exc.code}: {error_body}") from exc
    except urllib.error.URLError as exc:
        raise RuntimeError(f"Download failed: {exc}") from exc

    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(data)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Generate and download a video from the OpenAI Videos API.")
    parser.add_argument("--prompt", required=True, help="Text prompt for the video.")
    parser.add_argument("--model", default="sora-2", help="Video model to use. Default: sora-2")
    parser.add_argument("--seconds", type=int, default=8, help="Target duration in seconds. Default: 8")
    parser.add_argument("--resolution", default="1280x720", help="Output resolution. Default: 1280x720")
    parser.add_argument("--output", default="artifacts/generated/opening_intro.mp4", help="Output mp4 path.")
    parser.add_argument("--poll-interval", type=float, default=8.0, help="Polling interval in seconds.")
    parser.add_argument("--reference-image", help="Optional image path to upload first in a later iteration.")
    return parser.parse_args()


def create_video_job(args: argparse.Namespace, api_key: str) -> dict:
    payload = {
        "model": args.model,
        "prompt": args.prompt,
        "seconds": args.seconds,
        "resolution": args.resolution,
    }
    if args.reference_image:
        raise RuntimeError("Reference image upload is not wired yet. Run prompt-only generation first.")
    return request_json("POST", "/videos", api_key, payload)


def read_video_job(video_id: str, api_key: str) -> dict:
    return request_json("GET", f"/videos/{urllib.parse.quote(video_id)}", api_key)


def resolve_result_url(job: dict) -> str:
    output = job.get("output")
    if isinstance(output, list):
        for item in output:
            if isinstance(item, dict) and item.get("url"):
                return item["url"]
            if isinstance(item, str):
                return item
    if isinstance(output, dict) and output.get("url"):
        return output["url"]
    if isinstance(output, str):
        return output
    raise RuntimeError(f"Video job completed but no downloadable output was found: {json.dumps(job, ensure_ascii=False)}")


def main() -> int:
    args = parse_args()
    api_key = os.environ.get("OPENAI_API_KEY")
    if not api_key:
        print("OPENAI_API_KEY is not set.", file=sys.stderr)
        return 2

    print(f"Creating video job with model={args.model}, seconds={args.seconds}, resolution={args.resolution}")
    job = create_video_job(args, api_key)
    video_id = job.get("id")
    if not video_id:
        raise RuntimeError(f"Video job creation returned no id: {json.dumps(job, ensure_ascii=False)}")

    status = job.get("status", "unknown")
    print(f"Video job created: id={video_id}, status={status}")

    while status not in {"completed", "failed", "cancelled"}:
        time.sleep(args.poll_interval)
        job = read_video_job(video_id, api_key)
        status = job.get("status", "unknown")
        print(f"Video job update: id={video_id}, status={status}")

    if status != "completed":
        raise RuntimeError(f"Video job ended with status={status}: {json.dumps(job, ensure_ascii=False)}")

    output_url = resolve_result_url(job)
    output_path = pathlib.Path(args.output).expanduser()
    download_file(output_url, api_key, output_path)
    print(f"Downloaded video to {output_path.resolve()}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
