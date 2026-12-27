"""Time the production format chooser. Only synthetic formats, no network."""
import ast, json, statistics, subprocess, sys, time, urllib.parse
from pathlib import Path
path = Path("Palladium/Services/Python/palladium_ytdlp/ytdlp.py")
def resolve(ref=None):
    if ref and not Path(ref).exists():
        code = subprocess.check_output(["git","show",ref+":"+str(path)],text=True)
    else:
        code = Path(ref or path).read_text()
    scope = {"urllib":urllib}
    defs = [n for n in ast.parse(code).body if isinstance(n,ast.FunctionDef) and n.name.startswith("_discover_")]
    exec(compile(ast.Module(body=defs,type_ignores=[]),str(path),"exec"),scope)
    return scope["_discover_variants"]

versions = ([resolve(sys.argv[1])] if len(sys.argv)>1 else []) + [resolve()]
for n in [60,240,600]:
    entries = []
    for i in range(n):
        live = i%17 == 0
        entries.append(dict(url=f"https://cdn.example.test/{i}/movie." + ("m3u8" if live else "mp4"),
            protocol="m3u8_native" if live else "https",ext="mp4",vcodec="avc1" if i%7 else "none",
            acodec="aac" if i%5==1 or live else "none",height=180*(1+i%8),has_drm=i%23==0))
    info={"formats":entries}
    expected = versions[0](info)
    for cold in (True,False):
        times=[[] for fn in versions]
        for trial in range(60):
            for k in range(len(versions)):
                j=(trial+k)%len(versions)
                if cold: urllib.parse.clear_cache()
                start=time.perf_counter_ns()
                result=versions[j](info)
                elapsed=(time.perf_counter_ns()-start)/1e6
                assert result==expected and len(result)>0
                if trial>=9:times[j].append(elapsed)
        print(json.dumps(dict(n=n,cold=cold,runs=len(times[0]),ms=[[round(statistics.median(t),4),round(sorted(t)[48],4)] for t in times])))
