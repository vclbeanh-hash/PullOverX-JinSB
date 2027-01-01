#!/usr/bin/env python3
"""Build JinSB's repo.json and checksummed package from editable script sources."""
import hashlib, json
from pathlib import Path
ROOT=Path(__file__).resolve().parent
source=ROOT/'tweaks/PullOverX'
p=json.loads((source/'package.json').read_text())
script=(source/'tweak.js').read_text()
def write(path,data):
    data=(json.dumps(data,ensure_ascii=False,indent=2)+'\n').encode()
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_bytes(data)
    return hashlib.sha256(data).hexdigest()
entry={k:p[k] for k in ('id','name','version','author','section','description','only')}
file=f"packages/{p['id']}-{p['version']}.json"
checksum=write(ROOT/file,{**p,'script':script})
write(ROOT/'repo.json',{'name':'PullOver X • Tiếng Việt','description':'QuickSwitch và ứng dụng yêu thích cho JinSB • Bản thử nghiệm màn hình dọc.','packages':[{**entry,'file':file,'sha256':checksum}]})
print(file,checksum)
