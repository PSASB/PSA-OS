import os, pathlib, hashlib, json, subprocess, time
os.chdir(os.environ['RUNNER_TEMP'])
repo='repos/PSASB/PSA-OS/releases/491896669'
def get(path):
    return json.loads(subprocess.check_output(['gh','api',path]))
dest=get(repo)
assert dest['draft'] and dest['tag_name']=='twilight-0.4.1-pro'
def digest(path):
    with open(path,'rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()
def save(path):
    sha=digest(path)
    for i in range(4):
        assets=get(repo+'/assets')
        item=next((a for a in assets if a['name']==path.name),None)
        if item:
            if item['digest']!='sha256:'+sha: raise RuntimeError('Different asset already present')
            print('Verified',path.name,sha,flush=True)
            return sha+'  '+path.name
        if i<3:
            subprocess.run(['curl.exe','-fsS','-H','Authorization: Bearer '+os.environ['GH_TOKEN'],'-H','Content-Type: application/octet-stream','-X','POST','--upload-file',path.name,dest['upload_url'].split('{')[0]+'?name='+path.name,'-o','upload.json'])
            time.sleep(3)
    raise RuntimeError('Upload incomplete')
iso=pathlib.Path('Twilight-0.4.1.iso')
sums=[digest(iso)+'  '+iso.name]
with iso.open('rb') as f:
    for i in range(1, 1+(iso.stat().st_size+1879048191)//1879048192):
        part=pathlib.Path(str(iso)+'.%03d'%i)
        with part.open('wb') as out:
            for _ in range(224):
                buf=f.read(8388608)
                if not buf: break
                out.write(buf)
        assert part.stat().st_size
        sums.append(save(part))
        part.unlink()
    assert not f.read(1)
manifest=pathlib.Path('SHA256SUMS')
manifest.write_text(chr(10).join(sums)+chr(10),encoding='ascii',newline='')
print(sums[0])
save(manifest)