import os
from pathlib import Path
import tempfile
from unittest.mock import patch
import install as i

def scenario(failure="",interrupt=False):
    with tempfile.TemporaryDirectory() as td:
        r=Path(td);h=r/"journal";h.mkdir();sys=r/"sys";dst=sys/i.REL;dst.parent.mkdir(parents=True)
        orig=b"original";can=b"candidate";oh=i.digest(orig);ch=i.digest(can);dst.write_bytes(orig)
        (r/i.NAME).write_bytes(can); p0=i.REFERENCE; p1="BBBBBBBB-BBBB-4BBB-ABBB-BBBBBBBBBBBB"
        state={"sel":p0,"snaps":{p0:orig},"hit":False,"upd":0}
        def inj(key):
            if key==failure and not state["hit"]:
                state["hit"]=True
                if interrupt:raise KeyboardInterrupt
                raise RuntimeError("fixture "+failure)
        class Volume:
            def __init__(self,stack):self.id={"System":"dev"};self.last_meta={};self.reference=None;self.sys=None
            def mount(self,role):return sys if role=="System" else r
            def snap(self,n):self.last_meta={};return state["snaps"][n]
            def state(self):
                return names(),state["sel"],i.digest(state["snaps"][state["sel"]]),i.digest(dst.read_bytes())
            def pair(self):return {"os":[1,2,3]}
            def allow_update(self):pass
            def update(self):state["upd"]+=1;inj("update")
            def guard(self):pass
            def checkrole(self,x):pass
            def write(self,b,h,expected,times=None):
                assert i.digest(dst.read_bytes())==expected and i.digest(b)==h;dst.write_bytes(b);inj("write")
        def names():return {s:s for s in state["snaps"]}
        def command(*args,**kw):
            if args[0]==i.BLESS and "--create-snapshot" in args:
                state["sel"]=p1;state["snaps"][p1]=dst.read_bytes();inj("bless_after")
            elif args[0]==i.BLESS and "--snapshot" in args:state["sel"]=args[-1]
            else:raise AssertionError(args)
        with patch.object(i,"host_dir",return_value=h),patch.object(i,"Target",Volume),patch.object(i,"catalog",side_effect=lambda d:(names(),state["sel"])),patch.object(i,"cache_gate"),patch.object(i,"BASE",oh),patch.object(i,"CANDIDATE_SHA256",ch),patch.object(i,"__file__",str(r/"install.py")),patch.object(i,"cmd",side_effect=command),patch.object(i.os,"geteuid",return_value=0):
            i.execute("audit");assert not (h/"transaction.json").exists()
            if failure:
                try:i.execute("apply")
                except (RuntimeError,KeyboardInterrupt):pass
                else: raise AssertionError("fault not triggered")
                assert state["hit"]
            else:
                i.execute("apply");assert state["sel"]==p1 and dst.read_bytes()==can
                count=len(state["snaps"]);i.execute("apply");assert len(state["snaps"])==count
            i.execute("restore");assert state["sel"]==p0 and dst.read_bytes()==orig
            i.execute("restore");i.execute("audit")
for key,flag in [("",False),("write",False),("update",False),("bless_after",False),("write",True),("update",True),("bless_after",True)]:
    scenario(key,flag)
print("GG_SIMULATED_TRANSACTION_CASES_PASS 7")
