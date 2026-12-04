#!/usr/bin/env python3
"""Render optional Maven registry credentials into an ignored local settings file."""
import os
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

path = Path(sys.argv[1] if len(sys.argv) > 1 else ".mvn/settings.local.xml")
settings = ET.Element("settings", xmlns="http://maven.apache.org/SETTINGS/1.0.0")
url = os.environ.get("MAVEN_REPOSITORY_URL", "").strip()
if url:
    profiles = ET.SubElement(settings, "profiles")
    profile = ET.SubElement(profiles, "profile")
    ET.SubElement(profile, "id").text = "artifacts"
    repository = ET.SubElement(ET.SubElement(profile, "repositories"), "repository")
    ET.SubElement(repository, "id").text = "artifacts"
    ET.SubElement(repository, "url").text = url
    ET.SubElement(ET.SubElement(repository, "releases"), "enabled").text = "true"
    ET.SubElement(ET.SubElement(repository, "snapshots"), "enabled").text = "true"
    ET.SubElement(ET.SubElement(settings, "activeProfiles"), "activeProfile").text = "artifacts"
    username = os.environ.get("MAVEN_USERNAME", "")
    token = os.environ.get("MAVEN_TOKEN", "")
    if username or token:
        if not username or not token:
            raise SystemExit("Set both MAVEN_USERNAME and MAVEN_TOKEN for an authenticated registry.")
        server = ET.SubElement(ET.SubElement(settings, "servers"), "server")
        ET.SubElement(server, "id").text = "artifacts"
        ET.SubElement(server, "username").text = username
        ET.SubElement(server, "password").text = token
path.parent.mkdir(parents=True, exist_ok=True)
# Write credentials only to the explicitly requested ignored/temporary file; never print them.
fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
with os.fdopen(fd, "wb") as stream:
    ET.ElementTree(settings).write(stream, encoding="utf-8", xml_declaration=True)
try:
    path.chmod(0o600)
except OSError:
    pass  # Windows ACLs apply; the file remains ignored by Git and Docker.
print("Maven settings prepared; credentials were not printed.")
