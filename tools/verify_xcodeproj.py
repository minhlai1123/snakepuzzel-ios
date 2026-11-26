import os

base = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
pbx = os.path.join(base, "SnakePuzzle3D.xcodeproj", "project.pbxproj")

with open(pbx, "r", encoding="utf-8") as f:
    text = f.read()

missing = []
for line in text.splitlines():
    if 'path = "' in line:
        path = line.split('path = "')[1].split('"')[0]
        if path.endswith(".app") or path.endswith(".xctest"):
            continue
        full = os.path.join(base, path)
        if not os.path.exists(full):
            missing.append(path)

if missing:
    print("Missing files:", missing)
else:
    print("All referenced files exist! 100% verified!")
