#!/usr/bin/env python3
import hashlib, json, os, struct, tempfile, unittest, uuid
from pathlib import Path
import i07 as g

def make_binary(kind,identity,payload):
    return struct.pack('<IIIIIIII',0xfeedfacf,0x01000007,3,kind,1,24,0,0)+struct.pack('<II',0x1b,24)+uuid.UUID(identity).bytes+payload

class TestReconcile(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory();self.root=Path(self.tmp.name)
        self.a=self.root/'a';self.b=self.root/'b';self.c=self.root/'c'
        self.cache=uuid.uuid4().hex;self.build='fixture-os'
        self.old=self.mk(self.a,'revision-A',False);self.new=self.mk(self.b,'revision-B',True);self.third=self.mk(self.c,'revision-C',True)
        self.target={'build':self.build,'runtime':g.hashes(self.old),'container':uuid.uuid4().hex,'system_id':uuid.uuid4().hex,'data_id':uuid.uuid4().hex,'native_cache':self.cache,'account':{'uid':710,'gid':720}}
    def tearDown(self):self.tmp.cleanup()
    def mk(self,root,rev,overlay):
        m={}
        for k in sorted(g.PATHS):
            if k in g.OPTIONAL and not overlay:m[k]=None;continue
            p=root/k;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(make_binary(2 if k=='usr/libexec/hao' else 6,str(uuid.uuid4()),(rev+k).encode()));m[k]=g.macho_identity(p)
        return {'schema':1,'recipe':g.RECIPE,'revision':rev,'build':self.build,'provenance':{'source':'synthetic-test-fixture'},'abi':{'interface_format':2,'aot_format':8,'native_cache':self.cache,'cpu_profile':'fixture'},'artifacts':m}
    def maps(self,root):return {k:root/k for k in g.PATHS}
    def test_two_revisions_rehearsal(self):
        p=g.plan(self.target,self.old,self.new);r=g.rehearsal(p,self.maps(self.a),self.maps(self.b),self.root/'run');self.assertEqual(r['writes_per_transition'],[4,0,4,0,4,4]);self.assertEqual(r['restored'],g.hashes(self.old))
    def test_next_revision_no_rewrite(self):
        t={**self.target,'runtime':g.hashes(self.new),'account':{'uid':822,'gid':825},'system_id':uuid.uuid4().hex,'container':uuid.uuid4().hex};p=g.plan(t,self.new,self.third);r=g.rehearsal(p,self.maps(self.b),self.maps(self.c),self.root/'run');self.assertEqual(r['writes_per_transition'],[4,0,4,0,4,4])
    def test_idempotent_plan(self):
        p=g.plan({**self.target,'runtime':g.hashes(self.new)},self.old,self.new);self.assertEqual(p['delta'],{});self.assertEqual(p['status'],'no-op')
    def test_private_stage_idempotent(self):
        p=g.plan(self.target,self.old,self.new);w=self.root/'stage';self.assertEqual(g.prepare(w,p,self.maps(self.a),self.maps(self.b)),'prepared');self.assertEqual(g.prepare(w,p,self.maps(self.a),self.maps(self.b)),'already-prepared')
    def test_tamper_stage(self):
        p=g.plan(self.target,self.old,self.new);w=self.root/'stage';g.prepare(w,p,self.maps(self.a),self.maps(self.b));(w/'forward'/g.CORE).write_bytes(b'tamper');self.assertRaises(ValueError,g.verify,w,p)
    def test_tamper_candidate(self):
        p=g.plan(self.target,self.old,self.new);(self.b/g.CORE).write_bytes(b'tamper');self.assertRaises(ValueError,g.prepare,self.root/'stage',p,self.maps(self.a),self.maps(self.b));self.assertFalse((self.root/'stage').exists())
    def test_unrelated_change(self):
        p=g.plan(self.target,self.old,self.new);self.assertRaises(ValueError,g.simulate,{**g.hashes(self.old),g.CORE:'a'*64},p,'forward')
    def test_wrong_os(self):self.assertRaises(ValueError,g.plan,{**self.target,'build':'other'},self.old,self.new)
    def test_native_cache_changed(self):self.assertRaises(ValueError,g.plan,{**self.target,'native_cache':uuid.uuid4().hex},self.old,self.new)
    def test_abi_change_not_activated(self):
        self.new['abi']['interface_format']=3;p=g.plan(self.target,self.old,self.new);self.assertEqual(p['abi_changes'],['interface_format']);self.assertFalse(p['activation_authorized'])
    def test_install(self):
        p=g.plan({**self.target,'runtime':{k:None for k in g.PATHS}},None,self.new,'install');self.assertEqual(len(p['delta']),4);self.assertTrue(all(v['before'] is None for v in p['delta'].values()))
    def test_repair(self):
        p=g.plan(self.target,self.old,self.old,'repair');self.assertEqual(p['delta'],{})
    def test_manifest_digest(self):
        f=self.root/'manifest';f.write_bytes(g.canonical(self.new));self.assertEqual(g.load_manifest(f,g.sha(f)),self.new);self.assertRaises(ValueError,g.load_manifest,f,'0'*64)
    def test_dynamic_macho_uuid(self):
        self.assertNotEqual(g.macho_identity(self.a/g.CORE)['uuid'],g.macho_identity(self.b/g.CORE)['uuid']);self.assertEqual(g.macho_identity(self.b/g.CORE)['sha256'],self.new['artifacts'][g.CORE]['sha256'])
    def test_symlink(self):
        p=self.b/g.CORE;p.unlink();p.symlink_to(self.a/g.CORE);self.assertRaises(ValueError,g.at,self.b,g.CORE)
    def test_cache_actions(self):
        h='1'*64;gen=uuid.uuid4().hex;q={'generation':gen,'format':8,'guest_sha256':h,'validator':'upstream-hao-aot-check','cpu_profile':'fixture','scope':'system'};guests={k:h for k in ('ok','stale','missing','err','old','unknown','user')};proof={k:{**q,'rc':rc} for k,rc in [('ok',0),('stale',4),('missing',3),('err',1),('old',0),('user',0)]};proof['old']['generation']=uuid.uuid4().hex;proof['user']['scope']='other-user';self.assertEqual(g.aot_actions(guests,proof,gen,8,'fixture','system'),{'ok':'reuse','stale':'regenerate','missing':'regenerate','err':'check-with-upstream','old':'check-with-upstream','unknown':'check-with-upstream','user':'check-with-upstream'})
    def test_cache_inventory_not_full_validation(self):
        p=self.root/'test.aot';h=bytearray(144);h[:8]=b'HAOAOT2\0';struct.pack_into('<II',h,8,8,144);gen=uuid.uuid4().hex;h[32:48]=bytes.fromhex(gen);struct.pack_into('<Q',h,80,144);p.write_bytes(h);self.assertEqual(g.cache_header(p,8,gen),'needs-upstream-check');self.assertEqual(g.cache_header(p,8,uuid.uuid4().hex),'different-generation');self.assertEqual(g.cache_header(p,7,gen),'other-format');p.write_bytes(h+b'x');self.assertEqual(g.cache_header(p,8,gen),'invalid-extent')
    def test_reconcile_only_required(self):
        h='1'*64;gen=uuid.uuid4().hex;guests={k:h for k in ('valid','stale','error')};q={'generation':gen,'format':8,'guest_sha256':h,'validator':'upstream-hao-aot-check','cpu_profile':'fixture','scope':'system'};checked=[];built=[]
        def check(name,sha):checked.append(name);return {**q,'rc':0 if name in built else 1}
        def generate(name,sha):built.append(name);return 0
        r=g.reconcile_aot(guests,{'valid':{**q,'rc':0},'stale':{**q,'rc':4}},gen,8,'fixture','system',check,generate)
        self.assertEqual(built,['stale']);self.assertEqual(checked,['stale','error']);self.assertEqual(r['stale']['result'],'valid');self.assertEqual(r['error']['result'],'not-validated');self.assertFalse(r['valid']['checked'])
    def test_cache_pair_separate_generations(self):
        work=self.root/'cache-stage';work.mkdir(mode=0o700);gens={d:uuid.uuid4().hex for d in ('forward','rollback')};files={}
        for d,gen in gens.items():
            p=self.root/(d+'.aot');h=bytearray(144);h[:8]=b'HAOAOT2\0';struct.pack_into('<II',h,8,8,144);h[32:48]=bytes.fromhex(gen);struct.pack_into('<Q',h,80,144);p.write_bytes(h);sha=g.sha(p)
            files[d]=[{'name':'a'*32+'.aot','source':str(p),'sha256':sha,'scope':'system','proof':{'validator':'upstream-hao-aot-check','rc':0,'scope':'system','generation':gen,'cache_sha256':sha,'format':8}}]
        r=g.stage_cache_pair(work,gens,files);self.assertEqual(len(r['artifacts']),2);self.assertNotEqual(r['artifacts'][0]['path'],r['artifacts'][1]['path']);self.assertEqual(g.stage_cache_pair(work,gens,files),r);self.assertFalse(r['rollback_cache_complete'])
        files['forward'][0]['proof']['generation']=gens['rollback'];self.assertRaises(ValueError,g.stage_cache_pair,work,gens,files)
    def test_actual_evidence_replay(self):
        f=Path(__file__).parent/'evidence.json';e=json.loads(f.read_text());a=e['old'];b=e['new'];delta={k:{'before':a[k],'after':b[k]} for k in a if a[k]!=b[k]};p={'delta':delta};self.assertEqual(g.simulate(a,p,'forward'),b);self.assertEqual(g.simulate(b,p,'forward'),b);self.assertEqual(g.simulate(b,p,'rollback'),a);self.assertEqual(g.simulate(a,p,'rollback'),a);self.assertEqual(e['aot']['current_generation_headers'],960);self.assertEqual(e['aot']['prior_generation_headers'],2)

if __name__=='__main__':unittest.main(verbosity=2)
