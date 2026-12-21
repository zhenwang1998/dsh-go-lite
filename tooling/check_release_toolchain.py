#!/usr/bin/env python3
"""Verify the release build host matches tooling/release-toolchain.json.

This does not install anything. It makes the otherwise implicit Flutter, JDK,
Gradle, Android SDK, NDK, and CMake requirements explicit and fails a release
before packaging when the runner drifts. Android SDK components are checked
when ANDROID_HOME/ANDROID_SDK_ROOT (or app/android/local.properties) is set.
"""

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent
CONFIG = Path(__file__).resolve().parent / "release-toolchain.json"


def _output(argv):
    try:
        return subprocess.run(argv, capture_output=True, text=True, timeout=60, check=False)
    except (OSError, subprocess.TimeoutExpired):
        return None


def check(require_android: bool) -> list[str]:
    wanted = json.loads(CONFIG.read_text(encoding="utf-8"))
    problems: list[str] = []

    flutter = shutil.which("flutter")
    if not flutter:
        problems.append("flutter is not on PATH")
    else:
        result = _output([flutter, "--version", "--machine"])
        if result and result.returncode == 0:
            try:
                actual = json.loads(result.stdout).get("frameworkVersion")
            except json.JSONDecodeError:
                actual = None
            if actual != wanted["flutter"]:
                problems.append(f"Flutter {actual!r}, expected {wanted['flutter']}")
        else:
            problems.append("could not run flutter --version --machine")

    java = shutil.which("java")
    if not java:
        problems.append("java is not on PATH")
    else:
        result = _output([java, "-version"])
        text = (result.stderr + result.stdout) if result else ""
        if result is None or result.returncode != 0 or not re.search(r'version "17[.\"]', text):
            problems.append(f"JDK 17 required; got {text.strip() or 'unknown'}")

    gradle = shutil.which("gradle")
    if not gradle:
        problems.append("gradle is not on PATH")
    else:
        result = _output([gradle, "--version"])
        text = (result.stdout if result else "")
        match = re.search(r"Gradle\s+([0-9][^\s]*)", text)
        if not match or match.group(1) != wanted["gradle"]:
            problems.append(f"Gradle {match.group(1) if match else 'unknown'}, expected {wanted['gradle']}")

    if require_android:
        sdk = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
        if not sdk:
            props = ROOT / "app" / "android" / "local.properties"
            if props.is_file():
                match = re.search(r"^sdk\.dir=(.+)$", props.read_text(encoding="utf-8"), re.MULTILINE)
                sdk = match.group(1) if match else None
        if not sdk:
            problems.append("Android SDK path is not set (ANDROID_HOME/ANDROID_SDK_ROOT/local.properties)")
        else:
            sdk_path = Path(sdk)
            for relative in (
                f"platforms/android-{wanted['compileSdk']}",
                f"build-tools/{wanted['buildTools']}",
                f"ndk/{wanted['ndk']}",
                f"cmake/{wanted['cmake']}",
            ):
                if not (sdk_path / relative).is_dir():
                    problems.append(f"missing Android SDK component: {relative}")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--skip-android-sdk", action="store_true", help="check only Flutter/JDK/Gradle")
    args = parser.parse_args()
    problems = check(require_android=not args.skip_android_sdk)
    if problems:
        print("release toolchain check failed:", file=sys.stderr)
        for problem in problems:
            print(f"  - {problem}", file=sys.stderr)
        return 1
    print("release toolchain: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
