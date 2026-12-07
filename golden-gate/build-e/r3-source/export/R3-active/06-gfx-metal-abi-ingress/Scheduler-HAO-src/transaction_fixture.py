import os
from pathlib import Path
import tempfile
from unittest.mock import patch
import contextlib, io, json, fcntl, importlib.util
spec=importlib.util.spec_from_file_location("scheduler_installer",Path(__file__).with_name("install.py"))
i=importlib.util.module_from_spec(spec);spec.loader.exec_module(i)

def scenario(failure="",interrupt=False,recover_failure=False):
    with tempfile.TemporaryDirectory() as td:
        r=Path(td);h=r/"journal";h.mkdir();sys=r/"sys";dst=sys/i.REL;dst.parent.mkdir(parents=True)
        orig=b"original";can=b"candidate";oh=i.digest(orig);ch=i.digest(can);dst.write_bytes(orig)
        (r/i.NAME).write_bytes(can); p0="AAAAAAAA-AAAA-4AAA-8AAA-AAAAAAAAAAAA"; p1="BBBBBBBB-BBBB-4BBB-8BBB-BBBBBBBBBBBB";earlier="11111111-2222-4333-8444-555555555555"
        prior=r/"prior";prior.mkdir();(prior/"lock").write_bytes(b"")
        receipt={"original":earlier,"selected":p0,"base":i.PRIOR_BASE,"candidate":oh,"prior":[earlier],"pair":{k:[1,v,100,200] for k,v in i.PAIR.items()},"phase":"applied","container":i.CONTAINER}
        (prior/"transaction.json").write_text(json.dumps(receipt))
        state={"sel":p0,"snaps":{p0:orig,earlier:b"older"},"hit":False,"upd":0}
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
            def pair(self):return dict(i.PAIR_HASH)
            def allow_update(self):pass
            def update(self):state["upd"]+=1;inj("update")
            def guard(self):pass
            def checkrole(self,x):pass
            def write(self,b,h,expected,times=None):
                assert i.digest(dst.read_bytes())==expected and i.digest(b)==h;dst.write_bytes(b);inj("restore_write" if h==oh else "write")
        def names():return {s:s for s in state["snaps"]}
        def command(*args,**kw):
            if args[0]==i.BLESS and "--create-snapshot" in args:
                state["sel"]=p1;state["snaps"][p1]=dst.read_bytes();inj("bless_after")
            elif args[0]==i.BLESS and "--snapshot" in args:state["sel"]=args[-1];inj("restore_bless")
            else:raise AssertionError(args)
        with patch.object(i,"prior_dir",return_value=prior),patch.object(i,"checked_lockfile"),patch.object(i,"preceding_receipt",side_effect=lambda p:json.loads(p.read_bytes())),patch.object(i,"host_dir",return_value=h),patch.object(i,"Target",Volume),patch.object(i,"catalog",side_effect=lambda d:(names(),state["sel"])),patch.object(i,"cache_gate"),patch.object(i,"BASE",oh),patch.object(i,"CANDIDATE_SHA256",ch),patch.object(i,"__file__",str(r/"install.py")),patch.object(i,"cmd",side_effect=command),patch.object(i.os,"geteuid",return_value=0):
            i.execute("audit");assert not (h/"transaction.json").exists()
            # Shared prior lock is exclusive even though the journals are independent.
            with (prior/"lock").open("rb") as occupied:
                fcntl.flock(occupied,fcntl.LOCK_EX|fcntl.LOCK_NB)
                try:i.execute("audit")
                except BlockingIOError:pass
                else:raise AssertionError("parallel writer accepted")
            if failure and not recover_failure:
                try:i.execute("apply")
                except (RuntimeError,KeyboardInterrupt):pass
                else: raise AssertionError("fault not triggered")
                assert state["hit"]
            else:
                i.execute("apply");assert state["sel"]==p1 and dst.read_bytes()==can
                i.execute("audit")
                count=len(state["snaps"]);i.execute("apply");assert len(state["snaps"])==count
            if recover_failure:
                try:i.execute("restore")
                except (RuntimeError,KeyboardInterrupt):pass
                else:raise AssertionError("rollback fault not triggered")
                assert state["hit"]
            i.execute("restore");assert state["sel"]==p0 and dst.read_bytes()==orig
            i.execute("restore");i.execute("audit")
with contextlib.redirect_stdout(io.StringIO()):
    for key in ("write","update","bless_after"):
        for interrupt in (False,True):scenario(key,interrupt)
    for key in ("restore_write","restore_bless"):
        for interrupt in (False,True):scenario(key,interrupt,True)
    scenario()
print("GG_SIMULATED_TRANSACTION_CASES_PASS 11 (incl. interruption, native rollback, and resource lock)")
