#!/usr/bin/env python3
"""Export chat history from a sanitized OpenCode DB to JSON + readable Markdown.

Usage: python3 export-history.py <opencode.db> <output-dir>

The JSON keeps every message/part; encrypted provider reasoning blobs are
dropped because they are useless outside the app. The Markdown transcripts are
compact, for reading on GitHub.
"""
import json
import os
import sqlite3
import sys

MAX_TOOL_OUTPUT = 600


def trunc(text, limit):
    if not isinstance(text, str):
        return text
    return text if len(text) <= limit else text[:limit] + f"\n… [truncated {len(text) - limit} chars]"


def clean_part(data):
    """Drop encrypted reasoning payloads, keep everything else."""
    native = data.get("native")
    if isinstance(native, dict):
        native.pop("reasoningEncryptedContent", None)
        if not native:
            data.pop("native", None)
    return data


def main(db_path, out_dir):
    con = sqlite3.connect(db_path)
    con.row_factory = sqlite3.Row
    sessions = [dict(r) for r in con.execute("select * from session_v2 order by time_created")]
    out_sessions = []
    os.makedirs(os.path.join(out_dir, "transcripts"), exist_ok=True)

    for s in sessions:
        sid = s["id"]
        messages = []
        for m in con.execute(
            "select * from session_message where session_id=? order by seq", (sid,)
        ):
            m = dict(m)
            m["data"] = json.loads(m["data"])
            parts = []
            for p in con.execute(
                "select * from session_part where message_id=? order by ordinal", (m["id"],)
            ):
                p = dict(p)
                p["data"] = clean_part(json.loads(p["data"]))
                parts.append(p)
            m["parts"] = parts
            messages.append(m)
        out_sessions.append({"session": s, "messages": messages})

        # Markdown transcript
        lines = [f"# {s['title'] or sid}", "", f"- Session: `{sid}`",
                 f"- Directory: `{s['directory']}`",
                 f"- Model/agent info: see chat-history.json", ""]
        for m in messages:
            role = m["type"]
            lines.append(f"## {role}")
            lines.append("")
            for p in m["parts"]:
                d = p["data"]
                typ = p["type"]
                if typ == "text":
                    lines.append(d.get("text", ""))
                    lines.append("")
                elif typ == "reasoning":
                    txt = (d.get("text") or "").strip()
                    if txt:
                        lines.append(f"> _reasoning_: {trunc(txt, 400)}")
                        lines.append("")
                elif typ == "tool":
                    name = d.get("name", "?")
                    state = d.get("state", {})
                    inp = json.dumps(state.get("input", {}), ensure_ascii=False)
                    out_parts = []
                    for c in state.get("content") or []:
                        if isinstance(c, dict) and c.get("type") == "text":
                            out_parts.append(c.get("text", ""))
                    out = "\n".join(out_parts)
                    lines.append(f"- **tool `{name}`** input: `{trunc(inp, 300)}`")
                    if out:
                        lines.append("  ```")
                        for ln in trunc(out, MAX_TOOL_OUTPUT).splitlines()[:20]:
                            lines.append("  " + ln)
                        lines.append("  ```")
                    lines.append("")
        slug = "".join(ch if ch.isalnum() or ch in "-_" else "-" for ch in (s["title"] or sid))[:60]
        with open(os.path.join(out_dir, "transcripts", f"{slug}-{sid}.md"), "w", encoding="utf-8") as f:
            f.write("\n".join(lines) + "\n")

    with open(os.path.join(out_dir, "chat-history.json"), "w", encoding="utf-8") as f:
        json.dump({"exportedFrom": os.path.basename(db_path), "sessions": out_sessions}, f,
                  ensure_ascii=False, indent=1)
    print(f"exported {len(out_sessions)} sessions, {sum(len(x['messages']) for x in out_sessions)} messages")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
