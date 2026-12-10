import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
n60=('10.12 17:35 CAUZĂ (Dupa r2 2ee17787, jurnale 17:25 complete): fundalul dinamic lipsește pentru că efectele VFX ale Vremii NU SE COMPILEAZĂ: '
     'RenderPipelineDescriptor(particle_quad_vert, particle_quad_frag) 613.169×, (particle_quad_vert, NA) 204.392×, (custom_mesh_vert, vfx_custom_shader_WeatherVNDefaultBackground_shader_N::vfx_fragment) 32.181×; '
     'eroarea compilatorului: CompilerError 2 „Unhandled metadata type: air.amplification_id” (șirul există în GeForceAIRPlugin_real, backendul GPU vechi). Randarea Vremii merge pe GeForce (RENDER_LEGACY_ENTER caller=GeForceMTLDriver); drumul: MTLCompilerService → libMTLRestore request32023/buildLegacyAIR → MTLCompiler 32023 backendCompileModule → plugin MTLCompilerBuildRequestWithSerializedBitcode. '
     'Plus 3 căderi conținute de GG_E_COMPILER_GUARD (libLLVM 3802 parseBitcodeFile+0x153c96, ISS-052). K1g funcționează (GG_TEXVIEW 6 vederi ok, 0 refuzate; rampa ok). „Crash”-ul raportat de Dupa r2 = doar Weather cpu_resource .diag (bucla de recompilare VFX), nu cădere; Dupa r3 nu va mai număra .diag. '
     'Reparația SISTEMICĂ propusă (candidat GG-LEGACY-METAL-AIR-AMPLIFICATION, NECONSTRUIT, necontabilizat): în HAO, pe intrarea pluginului de compilator pentru ORICE GPU vechi, rescrierea bitcode-ului AIR: argumentul air.amplification_id înlocuit cu constanta 0 (număr de amplificare 1) și scos din semnătură; fără fișiere Apple modificate. '
     'Pas următor: GG-VFX-Date r1 73f49f17 (doar citire). || ')
n61=('10.12 17:35: ASTC creat (4 texturi fmt=212), dar fără drum de încărcare în jurnal (doar real_class_hooked) și 1 linie decoder/fail; precipitațiile depind și de aceleași efecte VFX necompilate (ISS-060). || ')
upd('GG-ISS-060', n60); upd('GG-ISS-061', n61)
open(p,'w',encoding='utf-8').write('\n'.join(lines))
