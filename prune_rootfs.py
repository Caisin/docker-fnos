#!/usr/bin/env python3
"""Stream a smaller fnOS root filesystem tar to docker import."""

import sys
import tarfile


EXCLUDED_TREES = (
    "boot",
    "usr/lib/firmware",
    "usr/lib/modules",
    "usr/lib/modules_trim",
    "usr/share/AAVMF",
    "usr/share/doc",
    "usr/share/man",
    "var/cache/apt",
    "var/lib/apt/lists",
)
KEPT_LOCALES = {"en", "en_GB", "en_US", "zh_CN"}


def normalized_name(name: str) -> str:
    return name.removeprefix("./").lstrip("/").rstrip("/")


def should_exclude(name: str) -> bool:
    path = normalized_name(name)
    if any(path == tree or path.startswith(f"{tree}/") for tree in EXCLUDED_TREES):
        return True

    if path.startswith("usr/lib/linux-image-"):
        return True

    locale_prefix = "usr/share/locale/"
    if path.startswith(locale_prefix):
        locale = path[len(locale_prefix) :].split("/", 1)[0]
        if not locale:
            return False
        return locale not in KEPT_LOCALES

    return False


def main() -> None:
    with tarfile.open(fileobj=sys.stdin.buffer, mode="r|gz") as source:
        with tarfile.open(fileobj=sys.stdout.buffer, mode="w|") as destination:
            for member in source:
                if should_exclude(member.name):
                    continue

                content = source.extractfile(member) if member.isfile() else None
                destination.addfile(member, content)


if __name__ == "__main__":
    main()
