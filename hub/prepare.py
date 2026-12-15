"""Generate replacement Python files from the team's original kit. No secrets copied."""
import hashlib
import sys
from pathlib import Path

src, dest = map(Path, sys.argv[1:3])

def read(name, digest):
    text = (src / name).read_text(encoding="utf-8-sig")
    if hashlib.sha256(text.encode()).hexdigest() != digest:
        raise SystemExit(name + " differs from the reviewed kit. Compare changes first.")
    return text

main = read("main.py", "845f7395828b7df96dffa3bb271a4f189c35be3b9a7a837cd5b97894ca2af23e")
queries = read("queries.py", "f2069cf24faf1fb5453a293f99d1eedb8a6348a8004920dfac765d74cac5aaf2")
a = queries.index('    "pg": {', queries.index("ACTIONS = {"))
b = queries.index('    "pg2": {', a)
queries = queries[:a] + '    "pg": enforcement_api.as_specs(),\n' + queries[b:]
queries = queries.replace("ACTIONS = {", "import enforcement_api\n\nACTIONS = {", 1)
a = main.index("def action(")
head, action = main[:a], main[a:]
action = action.replace("params = pick_params(spec, data)", '''params = (enforcement_api.bind(spec, data, pick_params)
              if source == "pg" else pick_params(spec, data))''', 1)
a = action.index("        cur = conn.cursor()")
b = action.index("        conn.commit()", a)
action = action[:a] + '''        if source == "pg":
            affected, returned = enforcement_api.execute(
                conn, spec, params, name, to_driver_sql(src, spec["sql"]))
        else:
''' + "".join("    "+line if line.strip() else line for line in action[a:b].splitlines(True)) + action[b:]
action = action.replace("        raise HTTPException(502,", '''        if source == "pg":
            raise HTTPException(502, "Enforcement action failed. Check records before retrying.") from None
        raise HTTPException(502,''', 1)
main = head.replace("from queries import ACTIONS", "import enforcement_api\nfrom queries import ACTIONS", 1) + action
dest.mkdir(parents=True, exist_ok=False)
for name, text in [("main.py", main), ("queries.py", queries),
                   ("enforcement_api.py", Path(__file__).with_name("enforcement_api.py").read_text(encoding="utf8"))]:
    compile(text, name, "exec")
    (dest/name).write_text(text, encoding="utf8")
print("Prepared three files in", dest)
