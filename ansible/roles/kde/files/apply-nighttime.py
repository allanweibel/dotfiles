#!/usr/bin/env python3
"""Configure KDE Plasma 6 Day-Night Cycle from its installed KConfigXT schema."""
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ET

KCFG_PATH = "/usr/share/config.kcfg/nighttimesettings.kcfg"


def local_tag(elem):
    return elem.tag.split("}")[-1]


def parse_hhmm(value):
    hour_str, minute_str = value.split(":", 1)
    return int(hour_str), int(minute_str)


def format_time_value(hour, minute, entry_type, default_val, is_evening):
    etype = entry_type.lower()
    dval = default_val.strip()

    # Handle QTime(h, m) or QTime(h, m, s) defaults (stored by KConfig as HH:MM:SS or HH:MM)
    if "qtime" in dval.lower() or ":" in dval or etype in ("string", "datetime", "time"):
        if dval.count(":") == 2 or len(re.findall(r"\d+", dval)) >= 3:
            return f"{hour:02d}:{minute:02d}:00"
        if dval.isdigit() and len(dval) == 4:
            return f"{hour:02d}{minute:02d}"
        return f"{hour:02d}:{minute:02d}"

    # Handle numeric representations (seconds since midnight, minutes since midnight, or HHMM)
    if etype in ("int", "uint"):
        if dval.isdigit():
            num = int(dval)
            if num >= 3600:
                return str(hour * 3600 + minute * 60)
            threshold = 1500 if is_evening else 600
            if num >= threshold:
                return f"{hour:02d}{minute:02d}" if dval.startswith("0") else str(hour * 100 + minute)
            return str(hour * 60 + minute)
        return str(hour * 3600 + minute * 60)

    return f"{hour:02d}:{minute:02d}"


def format_duration_value(minutes, default_val):
    dval = default_val.strip()
    if dval.isdigit() and int(dval) >= 600:
        return str(minutes * 60)
    return str(minutes)


def kwrite(cfg_file, group, key, value):
    subprocess.run(
        ["kwriteconfig6", "--file", cfg_file, "--group", group, "--key", key, "--", str(value)],
        check=True,
    )


def main():
    if not os.path.exists(KCFG_PATH):
        return 0

    sunrise_h, sunrise_m = parse_hhmm(sys.argv[1] if len(sys.argv) > 1 else "08:00")
    sunset_h, sunset_m = parse_hhmm(sys.argv[2] if len(sys.argv) > 2 else "20:00")
    transition_min = int(sys.argv[3] if len(sys.argv) > 3 else "30")

    root = ET.parse(KCFG_PATH).getroot()
    cfg_file = "knighttimerc"
    for child in root:
        if local_tag(child) == "kcfgfile" and child.attrib.get("name"):
            cfg_file = child.attrib["name"]
            break

    for group_el in root:
        if local_tag(group_el) != "group":
            continue
        group_name = group_el.attrib.get("name", "General")
        for entry_el in group_el:
            if local_tag(entry_el) != "entry":
                continue
            key = entry_el.attrib.get("key") or entry_el.attrib.get("name", "")
            key_l = key.lower()
            etype = entry_el.attrib.get("type", "String")
            default_val = ""
            choices = []
            for sub in entry_el:
                tag = local_tag(sub)
                if tag == "default" and sub.text:
                    default_val = sub.text.strip()
                elif tag == "choices":
                    for ch in sub:
                        if local_tag(ch) == "choice" and ch.attrib.get("name"):
                            choices.append(ch.attrib["name"])

            if choices and any(("time" in c.lower() or "custom" in c.lower()) for c in choices):
                for idx, cname in enumerate(choices):
                    if "time" in cname.lower() or "custom" in cname.lower():
                        val = str(idx) if (etype.lower() == "int" or default_val.isdigit()) else cname
                        kwrite(cfg_file, group_name, key, val)
                        break
            elif "sunrise" in key_l or "morning" in key_l:
                val = format_time_value(sunrise_h, sunrise_m, etype, default_val, is_evening=False)
                kwrite(cfg_file, group_name, key, val)
            elif "sunset" in key_l or "evening" in key_l:
                val = format_time_value(sunset_h, sunset_m, etype, default_val, is_evening=True)
                kwrite(cfg_file, group_name, key, val)
            elif "transition" in key_l or "duration" in key_l:
                val = format_duration_value(transition_min, default_val)
                kwrite(cfg_file, group_name, key, val)

    return 0


if __name__ == "__main__":
    sys.exit(main())
