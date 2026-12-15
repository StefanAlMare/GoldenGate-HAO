// GG-C2 K1y Encoder (CORE2, 15.12.2026) = Encoder-x.m + o singură schimbare: captura pcq omite descriptorii cu funcții legate sau
//   biblioteci dinamice (gg_pcq_linked, GG-C2-ISS-096). Restul fișierului e identic cu Encoder-x.m.
// Ordered encoder half of the AIR lowering ABI, shared by the driver and probes.
// Pipelines are selected by synthesized reflection, never client/function names.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <objc/runtime.h>
#import "frontend.h"
#import <stdio.h>
#import <stdatomic.h>
#import <dlfcn.h>
#import <stdlib.h>
#import <string.h>
static IMP gg_original_imp(Class c, SEL sel) {
    Method m=class_getInstanceMethod(c,sel);
    return m ? method_getImplementation(m) : NULL;
}
static _Atomic unsigned ggBindings, ggPipelines;

typedef id (*FBNewPipeline)(id,SEL,id,NSUInteger,id *,NSError **) __attribute__((ns_returns_retained));
typedef id (*FBNewQueue)(id,SEL) __attribute__((ns_returns_retained));
typedef id (*FBNewQueueCount)(id,SEL,NSUInteger) __attribute__((ns_returns_retained));

static char pipelineKey, encoderKey, hooksKey, parallelKey, parallelHooksKey, deviceHooksKey, queueHooksKey, commandHooksKey;
@interface FBState : NSObject
@property MTLRenderPassDescriptor *pass;
@property NSArray<NSDictionary *> *bindings;
@property NSMutableDictionary<NSNumber *, id<MTLTexture>> *clientTextures;
@property NSMutableSet<NSNumber *> *overridden;
@property BOOL busy;
@property NSMutableArray *resources;
@property NSMutableDictionary *views;
@property MTLWinding winding;
@property NSInteger vertexDrawSlot;
@property NSInteger fragmentDrawSlot;
@property NSMutableDictionary *vertexBuffers;
@property NSMutableDictionary *fragmentBuffers;
@end
@implementation FBState
- (instancetype)init { if ((self = [super init])) {
    _clientTextures = [NSMutableDictionary new]; _overridden = [NSMutableSet new];
    _resources = [NSMutableArray new]; _views = [NSMutableDictionary new];
    _vertexDrawSlot=-1;_fragmentDrawSlot=-1;_vertexBuffers=[NSMutableDictionary new];_fragmentBuffers=[NSMutableDictionary new];
} return self; }
@end

static void fail(NSString *why) {
    @throw [NSException exceptionWithName:@"FramebufferEmulationUnsupported" reason:why userInfo:nil];
}
static void hook(Class c, SEL selector, id block) {
    Method method = class_getInstanceMethod(c, selector);
    if (!method) fail(NSStringFromSelector(selector));
    class_replaceMethod(c, selector, imp_implementationWithBlock(block), method_getTypeEncoding(method));
}
static void record(id pipeline, MTLRenderPipelineReflection *reflection) {
    if (!pipeline) return;
    NSMutableArray *bindings = [NSMutableArray new];
    for (MTLArgument *arg in reflection.fragmentArguments) {
        if (!arg.active || arg.type != MTLArgumentTypeTexture || ![arg.name hasPrefix:@"__fbcompat_fb_attachment_"]) continue;
        NSString *number = [arg.name substringFromIndex:@"__fbcompat_fb_attachment_".length];
        NSScanner *scan = [NSScanner scannerWithString:number]; NSInteger attachment = -1;
        if (![scan scanInteger:&attachment] || !scan.atEnd || attachment < 0 || attachment > 7)
            fail(@"Invalid lowered attachment metadata");
        [bindings addObject:@{@"slot":@(arg.index), @"attachment":@(attachment), @"type":@(arg.textureType)}];
    }
    NSInteger vertex=-1,fragment=-1;
    for(MTLArgument *arg in reflection.vertexArguments)if(arg.active && arg.type==MTLArgumentTypeBuffer && [arg.name isEqual:@"__fbcompat_fb_draw"])vertex=arg.index;
    for(MTLArgument *arg in reflection.fragmentArguments)if(arg.active && arg.type==MTLArgumentTypeBuffer && [arg.name isEqual:@"__fbcompat_fb_draw"])fragment=arg.index;
    objc_setAssociatedObject(pipeline, &pipelineKey, @{@"bindings":bindings,@"vertex":@(vertex),@"fragment":@(fragment)}, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
static NSUInteger width(MTLPrimitiveType type) {
    switch (type) {
        case MTLPrimitiveTypePoint: return 1;
        case MTLPrimitiveTypeLine: return 2;
        case MTLPrimitiveTypeTriangle: return 3;
        case MTLPrimitiveTypeLineStrip: return 2;
        case MTLPrimitiveTypeTriangleStrip: return 3;
        default: fail(@"Strip topology requires preserving winding and primitive identity"); return 0;
    }
}
static BOOL strip(MTLPrimitiveType type) {return type==MTLPrimitiveTypeLineStrip || type==MTLPrimitiveTypeTriangleStrip;}
static NSUInteger primitiveCount(MTLPrimitiveType type,NSUInteger count) {
    NSUInteger size=width(type);return strip(type)?(count<size?0:count-size+1):count/size;
}
static void prepare(id<MTLRenderCommandEncoder> encoder, FBState *state,NSInteger vertex,NSUInteger instance,NSUInteger primitive) {
    if (!state.pass) fail(@"Framebuffer pipeline has no tracked render pass");
    if (state.pass.renderTargetArrayLength > 1) fail(@"Layered framebuffer input requires layer-aware lowering");
    for (NSDictionary *binding in state.bindings) {
        NSUInteger slot = [binding[@"slot"] unsignedIntegerValue];
        MTLRenderPassColorAttachmentDescriptor *attachment = state.pass.colorAttachments[[binding[@"attachment"] unsignedIntegerValue]];
        id<MTLTexture> texture = state.views[@(slot)] ?: attachment.texture;
        if (!texture) fail(@"Framebuffer input attachment is absent");
        if (attachment.depthPlane) fail(@"3D attachment depth-plane views require a separate lowering");
        if (!state.views[@(slot)] && (attachment.level || attachment.slice || texture.textureType == MTLTextureType2DArray || texture.textureType == MTLTextureTypeCube)) {
            texture = [texture newTextureViewWithPixelFormat:texture.pixelFormat
                textureType:(MTLTextureType)[binding[@"type"] unsignedIntegerValue]
                levels:NSMakeRange(attachment.level, 1) slices:NSMakeRange(attachment.slice, 1)];
            if (!texture) fail(@"Cannot make framebuffer subresource view");
        }
        if (texture.textureType != [binding[@"type"] unsignedIntegerValue]) fail(@"Framebuffer texture type differs from shader lowering");
        if (!state.views[@(slot)]) {state.views[@(slot)]=texture;[state.resources addObject:texture];}
        [encoder setFragmentTexture:texture atIndex:slot];
        [state.overridden addObject:@(slot)];
        unsigned count=atomic_fetch_add(&ggBindings,1)+1;
        if(count<=20)fprintf(stderr,"GG_KEPLER_BIND attachment=%lu slot=%lu texture=%s\n",
            (unsigned long)[binding[@"attachment"] unsignedIntegerValue],(unsigned long)slot,object_getClassName(texture));
    }
    uint32_t draw[4]={(uint32_t)vertex,(uint32_t)instance,(uint32_t)primitive,0};
    if(state.vertexDrawSlot>=0)[encoder setVertexBytes:draw length:sizeof(draw) atIndex:state.vertexDrawSlot];
    if(state.fragmentDrawSlot>=0)[encoder setFragmentBytes:draw length:sizeof(draw) atIndex:state.fragmentDrawSlot];
    [encoder textureBarrier];
}
static NSMutableDictionary *bufferState(FBState *state,BOOL vertex) {return vertex?state.vertexBuffers:state.fragmentBuffers;}
static void restoreBuffer(id<MTLRenderCommandEncoder> e,FBState *state,BOOL vertex,NSInteger slot) {
    if(slot<0)return;NSDictionary *binding=bufferState(state,vertex)[@(slot)];
    if(binding[@"bytes"]) {
        NSData *data=binding[@"bytes"];
        if(vertex)[e setVertexBytes:data.bytes length:data.length atIndex:slot];else [e setFragmentBytes:data.bytes length:data.length atIndex:slot];
    } else {
        id buffer=binding[@"buffer"];if(buffer==NSNull.null)buffer=nil;NSUInteger offset=[binding[@"offset"] unsignedIntegerValue];
        if(vertex)[e setVertexBuffer:buffer offset:offset atIndex:slot];else [e setFragmentBuffer:buffer offset:offset atIndex:slot];
    }
}
static void bufferHooks(Class c,BOOL vertex) {
    NSString *stage=vertex?@"Vertex":@"Fragment";
    SEL s=NSSelectorFromString([NSString stringWithFormat:@"set%@Buffer:offset:atIndex:",stage]);IMP p=gg_original_imp(c,s);
    hook(c,s,^(id e,id buffer,NSUInteger offset,NSUInteger index) {
        FBState *state=objc_getAssociatedObject(e,&encoderKey);
        if(!state.busy)bufferState(state,vertex)[@(index)]=@{@"buffer":buffer?:NSNull.null,@"offset":@(offset)};
        ((void(*)(id,SEL,id,NSUInteger,NSUInteger))p)(e,s,buffer,offset,index);
    });
    s=NSSelectorFromString([NSString stringWithFormat:@"set%@Bytes:length:atIndex:",stage]);p=gg_original_imp(c,s);
    hook(c,s,^(id e,const void *bytes,NSUInteger length,NSUInteger index) {
        FBState *state=objc_getAssociatedObject(e,&encoderKey);
        if(!state.busy)bufferState(state,vertex)[@(index)]=@{@"bytes":[NSData dataWithBytes:bytes length:length]};
        ((void(*)(id,SEL,const void *,NSUInteger,NSUInteger))p)(e,s,bytes,length,index);
    });
    s=NSSelectorFromString([NSString stringWithFormat:@"set%@Buffers:offsets:withRange:",stage]);p=gg_original_imp(c,s);
    hook(c,s,^(id e,const id<MTLBuffer> *buffers,const NSUInteger *offsets,NSRange range) {
        FBState *state=objc_getAssociatedObject(e,&encoderKey);
        if(!state.busy)for(NSUInteger i=0;i<range.length;++i)bufferState(state,vertex)[@(range.location+i)]=@{@"buffer":(id)buffers[i]?:NSNull.null,@"offset":@(offsets[i])};
        ((void(*)(id,SEL,const id *,const NSUInteger *,NSRange))p)(e,s,buffers,offsets,range);
    });
    s=NSSelectorFromString([NSString stringWithFormat:@"set%@BufferOffset:atIndex:",stage]);p=gg_original_imp(c,s);
    hook(c,s,^(id e,NSUInteger offset,NSUInteger index) {
        FBState *state=objc_getAssociatedObject(e,&encoderKey);
        if(!state.busy) {
            NSDictionary *old=bufferState(state,vertex)[@(index)];
            bufferState(state,vertex)[@(index)]=@{@"buffer":old[@"buffer"]?:NSNull.null,@"offset":@(offset)};
        }
        ((void(*)(id,SEL,NSUInteger,NSUInteger))p)(e,s,offset,index);
    });
}
static void encoderHooks(Class c) { @synchronized(FBState.class) {
    if (objc_getAssociatedObject(c, &hooksKey)) return;
    objc_setAssociatedObject(c, &hooksKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    bufferHooks(c,YES);bufferHooks(c,NO);
    SEL s = @selector(setFragmentTexture:atIndex:); IMP p = gg_original_imp(c, s);
    hook(c,s,^(id e,id texture,NSUInteger index) {
        FBState *state = objc_getAssociatedObject(e,&encoderKey);
        if (!state.busy) { if (texture) state.clientTextures[@(index)] = texture; else [state.clientTextures removeObjectForKey:@(index)]; }
        ((void(*)(id,SEL,id,NSUInteger))p)(e,s,texture,index);
    });
    s=@selector(setFrontFacingWinding:);p=gg_original_imp(c,s);
    hook(c,s,^(id e,MTLWinding winding) {
        FBState *state=objc_getAssociatedObject(e,&encoderKey);if(!state.busy)state.winding=winding;
        ((void(*)(id,SEL,MTLWinding))p)(e,s,winding);
    });
    s = @selector(setFragmentTextures:withRange:); p = gg_original_imp(c,s);
    hook(c,s,^(id e,const id<MTLTexture> *textures,NSRange range) {
        FBState *state = objc_getAssociatedObject(e,&encoderKey);
        if (!state.busy) for (NSUInteger i=0;i<range.length;++i) {
            if (textures[i]) state.clientTextures[@(range.location+i)] = textures[i];
            else [state.clientTextures removeObjectForKey:@(range.location+i)];
        }
        ((void(*)(id,SEL,const id *,NSRange))p)(e,s,textures,range);
    });
    s = @selector(setRenderPipelineState:); p = gg_original_imp(c,s);
    hook(c,s,^(id<MTLRenderCommandEncoder> e,id ps) {
        FBState *state = objc_getAssociatedObject(e,&encoderKey);
        if(!state){((void(*)(id,SEL,id))p)(e,s,ps);return;}
        state.busy = YES;
        @try {
            for (NSNumber *slot in state.overridden) [e setFragmentTexture:state.clientTextures[slot] atIndex:slot.unsignedIntegerValue];
            restoreBuffer(e,state,YES,state.vertexDrawSlot);restoreBuffer(e,state,NO,state.fragmentDrawSlot);
        }
        @finally { state.busy = NO; }
        [state.overridden removeAllObjects]; [state.views removeAllObjects]; NSDictionary *info=objc_getAssociatedObject(ps,&pipelineKey);
        state.bindings=info[@"bindings"];state.vertexDrawSlot=info?[info[@"vertex"] integerValue]:-1;state.fragmentDrawSlot=info?[info[@"fragment"] integerValue]:-1;
        ((void(*)(id,SEL,id))p)(e,s,ps);
    });
    SEL direct = @selector(drawPrimitives:vertexStart:vertexCount:instanceCount:baseInstance:);
    IMP directIMP = gg_original_imp(c,direct);
    void (^drawDirect)(id,MTLPrimitiveType,NSUInteger,NSUInteger,NSUInteger,NSUInteger) =
        ^(id e,MTLPrimitiveType type,NSUInteger start,NSUInteger count,NSUInteger instances,NSUInteger base) {
        FBState *state = objc_getAssociatedObject(e,&encoderKey);
        if (!state.bindings.count || state.busy) {
            ((void(*)(id,SEL,NSUInteger,NSUInteger,NSUInteger,NSUInteger,NSUInteger))directIMP)(e,direct,type,start,count,instances,base); return;
        }
        NSUInteger size = width(type);
        state.busy = YES;
        @try {
            for (NSUInteger instance=0;instance<instances;++instance)
                for (NSUInteger primitive=0;primitive<primitiveCount(type,count);++primitive) {
                    prepare(e,state,start,base,primitive);
                    if(type==MTLPrimitiveTypeTriangleStrip)[e setFrontFacingWinding:state.winding^(primitive&1)];
                    ((void(*)(id,SEL,NSUInteger,NSUInteger,NSUInteger,NSUInteger,NSUInteger))directIMP)(e,direct,type,start+primitive*(strip(type)?1:size),size,1,base+instance);
                }
        } @finally { if(type==MTLPrimitiveTypeTriangleStrip)[e setFrontFacingWinding:state.winding];state.busy = NO; }
    };
    hook(c,direct,^(id e,NSUInteger a,NSUInteger b,NSUInteger n,NSUInteger i,NSUInteger base){drawDirect(e,a,b,n,i,base);});
    s=@selector(drawPrimitives:vertexStart:vertexCount:instanceCount:); p=gg_original_imp(c,s);
    hook(c,s,^(id e,NSUInteger a,NSUInteger b,NSUInteger n,NSUInteger i){
        FBState *state=objc_getAssociatedObject(e,&encoderKey);
        if (state.bindings.count && !state.busy) drawDirect(e,a,b,n,i,0);
        else ((void(*)(id,SEL,NSUInteger,NSUInteger,NSUInteger,NSUInteger))p)(e,s,a,b,n,i);
    });
    s=@selector(drawPrimitives:vertexStart:vertexCount:); p=gg_original_imp(c,s);
    hook(c,s,^(id e,NSUInteger a,NSUInteger b,NSUInteger n){
        FBState *state=objc_getAssociatedObject(e,&encoderKey);
        if (state.bindings.count && !state.busy) drawDirect(e,a,b,n,1,0);
        else ((void(*)(id,SEL,NSUInteger,NSUInteger,NSUInteger))p)(e,s,a,b,n);
    });
    SEL indexed=@selector(drawIndexedPrimitives:indexCount:indexType:indexBuffer:indexBufferOffset:instanceCount:baseVertex:baseInstance:);
    IMP indexedIMP=gg_original_imp(c,indexed);
    void (^drawIndexed)(id,MTLPrimitiveType,NSUInteger,MTLIndexType,id,NSUInteger,NSUInteger,NSInteger,NSUInteger)=
        ^(id e,MTLPrimitiveType type,NSUInteger count,MTLIndexType it,id buffer,NSUInteger offset,NSUInteger instances,NSInteger vertex,NSUInteger base) {
        FBState *state=objc_getAssociatedObject(e,&encoderKey);
        if (!state.bindings.count || state.busy) {
            ((void(*)(id,SEL,NSUInteger,NSUInteger,NSUInteger,id,NSUInteger,NSUInteger,NSInteger,NSUInteger))indexedIMP)(e,indexed,type,count,it,buffer,offset,instances,vertex,base); return;
        }
        NSUInteger size=width(type),stride=it==MTLIndexTypeUInt16?2:4;
        state.busy=YES;
        @try {
            for(NSUInteger instance=0;instance<instances;++instance)
                for(NSUInteger primitive=0;primitive<primitiveCount(type,count);++primitive) {
                    prepare(e,state,vertex,base,primitive);
                    if(type==MTLPrimitiveTypeTriangleStrip)[e setFrontFacingWinding:state.winding^(primitive&1)];
                    ((void(*)(id,SEL,NSUInteger,NSUInteger,NSUInteger,id,NSUInteger,NSUInteger,NSInteger,NSUInteger))indexedIMP)(e,indexed,type,size,it,buffer,offset+primitive*(strip(type)?1:size)*stride,1,vertex,base+instance);
                }
        } @finally {if(type==MTLPrimitiveTypeTriangleStrip)[e setFrontFacingWinding:state.winding];state.busy=NO;}
    };
    hook(c,indexed,^(id e,NSUInteger a,NSUInteger n,NSUInteger t,id b,NSUInteger o,NSUInteger i,NSInteger v,NSUInteger base){drawIndexed(e,a,n,t,b,o,i,v,base);});
    s=@selector(drawIndexedPrimitives:indexCount:indexType:indexBuffer:indexBufferOffset:instanceCount:);p=gg_original_imp(c,s);
    hook(c,s,^(id e,NSUInteger a,NSUInteger n,NSUInteger t,id b,NSUInteger o,NSUInteger i){
        FBState *state=objc_getAssociatedObject(e,&encoderKey);
        if(state.bindings.count && !state.busy)drawIndexed(e,a,n,t,b,o,i,0,0);
        else ((void(*)(id,SEL,NSUInteger,NSUInteger,NSUInteger,id,NSUInteger,NSUInteger))p)(e,s,a,n,t,b,o,i);
    });
    s=@selector(drawIndexedPrimitives:indexCount:indexType:indexBuffer:indexBufferOffset:);p=gg_original_imp(c,s);
    hook(c,s,^(id e,NSUInteger a,NSUInteger n,NSUInteger t,id b,NSUInteger o){
        FBState *state=objc_getAssociatedObject(e,&encoderKey);
        if(state.bindings.count && !state.busy)drawIndexed(e,a,n,t,b,o,1,0,0);
        else ((void(*)(id,SEL,NSUInteger,NSUInteger,NSUInteger,id,NSUInteger))p)(e,s,a,n,t,b,o);
    });
    // Do not silently execute a lowered shader with unbound attachments.
    s=@selector(drawPrimitives:indirectBuffer:indirectBufferOffset:);p=gg_original_imp(c,s);
    hook(c,s,^(id e,NSUInteger a,id b,NSUInteger o){
        FBState *state=objc_getAssociatedObject(e,&encoderKey);
        if(state.bindings.count)fail(@"Indirect draws need GPU-side primitive expansion");
        ((void(*)(id,SEL,NSUInteger,id,NSUInteger))p)(e,s,a,b,o);
    });
    s=@selector(drawIndexedPrimitives:indexType:indexBuffer:indexBufferOffset:indirectBuffer:indirectBufferOffset:);p=gg_original_imp(c,s);
    hook(c,s,^(id e,NSUInteger a,NSUInteger t,id b,NSUInteger o,id indirect,NSUInteger io){
        FBState *state=objc_getAssociatedObject(e,&encoderKey);
        if(state.bindings.count)fail(@"Indirect indexed draws need GPU-side primitive expansion");
        ((void(*)(id,SEL,NSUInteger,NSUInteger,id,NSUInteger,id,NSUInteger))p)(e,s,a,t,b,o,indirect,io);
    });
}}

static FBState *trackEncoder(id e,MTLRenderPassDescriptor *desc) {
    if(!e)return nil;
    encoderHooks(object_getClass(e));FBState *state=[FBState new];state.pass=[desc copy];
    objc_setAssociatedObject(e,&encoderKey,state,OBJC_ASSOCIATION_RETAIN_NONATOMIC);return state;
}
static void parallelHooks(Class c) { @synchronized(FBState.class) {
    if(objc_getAssociatedObject(c,&parallelHooksKey))return;
    objc_setAssociatedObject(c,&parallelHooksKey,@YES,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    SEL selector=@selector(renderCommandEncoder);IMP original=gg_original_imp(c,selector);
    hook(c,selector,^id(id parent) {
        id e=((id(*)(id,SEL))original)(parent,selector);if(!e)return nil;
        NSDictionary *context=objc_getAssociatedObject(parent,&parallelKey);
        FBState *state=trackEncoder(e,context[@"pass"]);NSMutableArray *lifetime=context[@"lifetime"];
        @synchronized(lifetime){[lifetime addObject:state];}return e;
    });
}}

static void commandHooks(Class c) { @synchronized(FBState.class) {
    if(!c || objc_getAssociatedObject(c,&commandHooksKey))return;
    objc_setAssociatedObject(c,&commandHooksKey,@YES,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    SEL s=@selector(renderCommandEncoderWithDescriptor:);IMP p=gg_original_imp(c,s);
    hook(c,s,^id(id command,MTLRenderPassDescriptor *desc){
        id e=((id(*)(id,SEL,id))p)(command,s,desc);if(!e)return nil;
        FBState *state=trackEncoder(e,desc);
        // The command buffer can be unretained and the encoder can die before commit.
        // Keep generated views and pass attachments until the GPU has finished.
        [command addCompletedHandler:^(id<MTLCommandBuffer> finished){(void)finished;(void)state.resources;}];
        return e;
    });
    s=@selector(parallelRenderCommandEncoderWithDescriptor:);p=gg_original_imp(c,s);
    hook(c,s,^id(id command,MTLRenderPassDescriptor *desc) {
        id parent=((id(*)(id,SEL,id))p)(command,s,desc);if(!parent)return nil;
        parallelHooks(object_getClass(parent));NSMutableArray *lifetime=[NSMutableArray new];
        objc_setAssociatedObject(parent,&parallelKey,@{@"pass":[desc copy],@"lifetime":lifetime},OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [command addCompletedHandler:^(id<MTLCommandBuffer> finished){(void)finished;(void)lifetime.count;}];return parent;
    });
}}

static void queueHooks(Class c) { @synchronized(FBState.class) {
    if(!c || objc_getAssociatedObject(c,&queueHooksKey))return;
    objc_setAssociatedObject(c,&queueHooksKey,@YES,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    for(NSString *name in @[@"commandBuffer",@"commandBufferWithUnretainedReferences"]) {
        SEL selector=NSSelectorFromString(name);IMP original=gg_original_imp(c,selector);
        hook(c,selector,^id(id queue){id cb=((id(*)(id,SEL))original)(queue,selector);if(cb)commandHooks(object_getClass(cb));return cb;});
    }
    SEL selector=@selector(commandBufferWithDescriptor:);
    if(class_getInstanceMethod(c,selector)) {
        IMP original=gg_original_imp(c,selector);
        hook(c,selector,^id(id queue,id desc){id cb=((id(*)(id,SEL,id))original)(queue,selector,desc);if(cb)commandHooks(object_getClass(cb));return cb;});
    }
}}
// GG-C2 PRECOMPILARE r3 (CORE2, ISS-054, GG-C2-METAL-PRECOMPILE-R1): înlocuiește captura r1/r2. Comportament Metal neschimbat.
// K1w (14.12.2026): aceeași captură pe baza K1v (Encoder b28f1da0), fără plafonul de 16 MB al bitcode-ului. Pragul de 2 s rămâne:
//   măsurat pe Golden C2N (garda r3, 14.12, 84 compilări DONE): cea mai lungă compilare normală 1114 ms, Xgc 11-21 min.
// Orice cerere de pipeline de randare care nu s-a terminat după 2 s (în orice proces care folosește această bibliotecă) e trecută
// o singură dată în coada de precompilare din cache-ul propriu al procesului: $DARWIN_USER_CACHE_DIR/ro.goldengate.pcq/<cheie>/
// (v.air, f.air = bitcode-ul AIR original, desc.plist = descriptorul + identitatea clientului). Agentul ro.goldengate.pcq o compilează
// în afara watchdog-ului, în același spațiu de cache, ca la următoarea cerere să fie reutilizată. Doar citire din obiectele Metal.
// Jurnal: în procesele com.apple.WebKit.* câte o linie GG_PCAP BEGIN/END (măsurare), plus GG_PCQ pentru fiecare intrare scrisă.
// K1x (15.12.2026, CORE2, BL-C2-PCQ-SANDBOX-RESTURI): în procesele din sandbox captura K1w eșua („You don't have permission to save the
//   file v.air”, procesul GPU WebKit, scanarea R4): sandbox-ul permitea crearea dosarului temporar, nu și scrierea sau ștergerea fișierelor,
//   deci rămâneau dosare goale .<cheie>.<pid>. K1x alege locul cozii ÎNAINTE de orice scriere, după ce permite sandbox-ul procesului
//   (sandbox_check, fără raport de încălcare): întâi $DARWIN_USER_CACHE_DIR/ro.goldengate.pcq (ca înainte), apoi dosarul cache-ului Metal
//   al procesului, $DARWIN_USER_CACHE_DIR/<bundle>/com.apple.metal/ro.goldengate.pcq (orice proces care folosește Metal are voie să-și
//   scrie cache-ul acolo). Dacă niciun loc nu e permis, nu se creează nimic (o linie GG_PCQ fără-loc). Agentul r5 citește ambele locuri.
#include <os/log.h>
// sandbox_check (libsystem_sandbox, re-exportat de libSystem): 0 = operația e permisă
extern int sandbox_check(pid_t pid, const char *operation, int type, ...);
extern const int SANDBOX_CHECK_NO_REPORT;
#define GG_SANDBOX_FILTER_NONE 0
#define GG_SANDBOX_FILTER_PATH 1
#include <CommonCrypto/CommonDigest.h>
static os_log_t gg_cap_log(void) {
    static os_log_t l; static int on; static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSString *bid=[[NSBundle mainBundle] bundleIdentifier];
        on=[bid hasPrefix:@"com.apple.WebKit."] && !getenv("GG_PIPELINE_CAPTURE_DISABLE");
        l=os_log_create("ro.goldengate.pipeline","capture");
    });
    return on ? l : NULL;
}
static os_log_t gg_pcq_log(void) { static os_log_t l; static dispatch_once_t o; dispatch_once(&o,^{ l=os_log_create("ro.goldengate.pipeline","pcq"); }); return l; }
static int gg_pcq_on(void) { static int on; static dispatch_once_t o; dispatch_once(&o,^{ on=!getenv("GG_PCQ_HELPER") && !getenv("GG_PCQ_DISABLE"); }); return on; }
static _Atomic unsigned ggCapSeq;
static NSMutableSet *ggCapDone, *ggPcqSeen; static NSLock *ggCapLock;
static NSData *gg_air(id<MTLFunction> f) {
    if (!f || ![(id)f respondsToSelector:@selector(bitcodeData)]) return nil;
    @try { if (f.functionConstantsDictionary.count) return nil; } @catch(id e) {}
    NSData *b=nil; @try { b=(NSData *)[(id)f performSelector:@selector(bitcodeData)]; } @catch(id e) {}
    return b.length ? [NSData dataWithData:b] : nil;   // K1w: fără plafon de mărime (regula Alex 14.12: nicio limită fără date măsurate)
}
static NSDictionary *gg_desc_plist(MTLRenderPipelineDescriptor *d, NSUInteger flags) {
    NSMutableDictionary *m=[NSMutableDictionary dictionary];
    m[@"label"]=d.label?:@""; m[@"rasterSampleCount"]=@(d.rasterSampleCount); m[@"alphaToCoverage"]=@(d.alphaToCoverageEnabled);
    m[@"alphaToOne"]=@(d.alphaToOneEnabled); m[@"rasterization"]=@(d.rasterizationEnabled); m[@"topology"]=@(d.inputPrimitiveTopology);
    m[@"depthFormat"]=@(d.depthAttachmentPixelFormat); m[@"stencilFormat"]=@(d.stencilAttachmentPixelFormat);
    m[@"supportICB"]=@(d.supportIndirectCommandBuffers); m[@"options"]=@(flags);
    @try { m[@"maxVertexAmplification"]=@(d.maxVertexAmplificationCount); } @catch(id e) {}
    NSMutableArray *ca=[NSMutableArray array];
    for (NSUInteger i=0;i<8;i++) { MTLRenderPipelineColorAttachmentDescriptor *c=d.colorAttachments[i]; if (c.pixelFormat==MTLPixelFormatInvalid) continue;
        [ca addObject:@{@"i":@(i),@"format":@(c.pixelFormat),@"blend":@(c.blendingEnabled),@"srcRGB":@(c.sourceRGBBlendFactor),@"dstRGB":@(c.destinationRGBBlendFactor),
            @"opRGB":@(c.rgbBlendOperation),@"srcA":@(c.sourceAlphaBlendFactor),@"dstA":@(c.destinationAlphaBlendFactor),@"opA":@(c.alphaBlendOperation),@"mask":@(c.writeMask)}]; }
    m[@"color"]=ca;
    NSMutableArray *vb=[NSMutableArray array], *fb=[NSMutableArray array];
    for (NSUInteger i=0;i<31;i++) { MTLMutability a=d.vertexBuffers[i].mutability, b=d.fragmentBuffers[i].mutability;
        if (a!=MTLMutabilityDefault) [vb addObject:@{@"i":@(i),@"m":@(a)}]; if (b!=MTLMutabilityDefault) [fb addObject:@{@"i":@(i),@"m":@(b)}]; }
    m[@"vertexBuffers"]=vb; m[@"fragmentBuffers"]=fb;
    MTLVertexDescriptor *vd=d.vertexDescriptor; NSMutableArray *at=[NSMutableArray array], *ly=[NSMutableArray array];
    for (NSUInteger i=0;vd && i<31;i++) { MTLVertexAttributeDescriptor *x=vd.attributes[i]; if (x.format!=MTLVertexFormatInvalid) [at addObject:@{@"i":@(i),@"format":@(x.format),@"offset":@(x.offset),@"buffer":@(x.bufferIndex)}];
        MTLVertexBufferLayoutDescriptor *y=vd.layouts[i]; if (y.stride) [ly addObject:@{@"i":@(i),@"stride":@(y.stride),@"step":@(y.stepFunction),@"rate":@(y.stepRate)}]; }
    m[@"attributes"]=at; m[@"layouts"]=ly;
    return m;
}
// K1x: un loc e bun doar dacă sandbox-ul permite tot ce face scrierea: crearea dosarelor și a fișierelor, scrierea datelor, mutarea
// (rename) și ștergerea la eșec. În afara sandbox-ului totul e permis și rămâne locul de până acum.
static BOOL gg_pcq_allowed(NSString *base) {
    NSString *tmp=[base stringByAppendingPathComponent:@".k.1"], *file=[tmp stringByAppendingPathComponent:@"v.air"], *dst=[base stringByAppendingPathComponent:@"k"];
    struct { NSString *path; const char *op; } need[]={
        {base,"file-write-create"},                                              // dosarul cozii (createDirectory cu intermediare)
        {tmp,"file-write-create"},{tmp,"file-write-unlink"},                     // dosarul temporar: creat, mutat (rename) sau șters la eșec
        {file,"file-write-create"},{file,"file-write-data"},{file,"file-write-unlink"},   // v.air, f.air, desc.plist
        {dst,"file-write-create"}};                                              // ținta rename-ului
    for (size_t i=0;i<sizeof need/sizeof *need;i++)
        if (sandbox_check(getpid(),need[i].op,GG_SANDBOX_FILTER_PATH|SANDBOX_CHECK_NO_REPORT,need[i].path.fileSystemRepresentation)!=0) return NO;
    return YES;
}
static NSString *gg_pcq_base(NSString *cache) {
    NSString *first=[cache stringByAppendingPathComponent:@"ro.goldengate.pcq"];
    if (sandbox_check(getpid(),NULL,GG_SANDBOX_FILTER_NONE)==0) return first;          // proces fără sandbox: locul de până acum
    if (gg_pcq_allowed(first)) return first;
    NSString *bid=NSBundle.mainBundle.bundleIdentifier;
    if (bid.length && [bid rangeOfString:@"/"].location==NSNotFound) {
        NSString *metal=[[[cache stringByAppendingPathComponent:bid] stringByAppendingPathComponent:@"com.apple.metal"] stringByAppendingPathComponent:@"ro.goldengate.pcq"];
        if (gg_pcq_allowed(metal)) return metal;
    }
    return nil;
}
// scrie intrarea: director temporar, apoi rename (agentul ia doar intrări complete); o dată per cheie per proces
// K1y (15.12.2026, CORE2, GG-C2-ISS-096): un descriptor care leagă funcții vizibile/externe (linkedFunctions: functions, binaryFunctions,
//   privateFunctions, groups) sau biblioteci dinamice (preloadedLibraries) nu se poate reface din v.air + f.air: agentul primea
//   „unresolved visible function reference” la fiecare reluare (fundalul VFX al Vremii, scanarea R5: 48 de eșecuri). Nu se capturează.
static BOOL gg_pcq_linked(MTLRenderPipelineDescriptor *d) {
    @try {
        for (NSString *k in @[@"vertexLinkedFunctions",@"fragmentLinkedFunctions"]) {
            if (![d respondsToSelector:NSSelectorFromString(k)]) continue;
            MTLLinkedFunctions *l=[d valueForKey:k];
            if (l.functions.count || l.binaryFunctions.count || l.privateFunctions.count || l.groups.count) return YES;
        }
        for (NSString *k in @[@"vertexPreloadedLibraries",@"fragmentPreloadedLibraries"]) {
            if (![d respondsToSelector:NSSelectorFromString(k)]) continue;
            NSArray *a=[d valueForKey:k]; if (a.count) return YES;
        }
    } @catch(id e) { return YES; }   // descriptor necunoscut: nu se capturează ce nu se poate reface sigur
    return NO;
}
static void gg_pcq_write(MTLRenderPipelineDescriptor *d, NSUInteger flags, double after) {
    id<MTLFunction> v=d.vertexFunction, f=d.fragmentFunction; NSData *va=gg_air(v), *fa=gg_air(f);
    if (!va || !fa) { os_log(gg_pcq_log(),"GG_PCQ omis (fără AIR sau funcție specializată) frag=%{public}s",f.name.UTF8String?:"-"); return; }
    if (gg_pcq_linked(d)) { os_log(gg_pcq_log(),"GG_PCQ omis (funcții legate sau biblioteci dinamice) frag=%{public}s",f.name.UTF8String?:"-"); return; }
    NSMutableDictionary *m=[gg_desc_plist(d,flags) mutableCopy];
    m[@"vertex"]=v.name?:@""; m[@"fragment"]=f.name?:@"";
    NSData *core=[NSPropertyListSerialization dataWithPropertyList:m format:NSPropertyListBinaryFormat_v1_0 options:0 error:nil];
    NSMutableData *all=[NSMutableData dataWithData:va]; [all appendData:fa]; [all appendData:core?:[NSData data]];
    unsigned char h[CC_SHA256_DIGEST_LENGTH]; CC_SHA256(all.bytes,(CC_LONG)all.length,h);
    NSMutableString *key=[NSMutableString string]; for (int i=0;i<12;i++) [key appendFormat:@"%02x",h[i]];
    [ggCapLock lock]; BOOL seen=[ggPcqSeen containsObject:key]; if (!seen) [ggPcqSeen addObject:key]; [ggCapLock unlock]; if (seen) return;
    char cd[1024]={0}; confstr(_CS_DARWIN_USER_CACHE_DIR,cd,sizeof cd); if (!cd[0]) return;
    NSString *base=gg_pcq_base([NSString stringWithUTF8String:cd]);   // K1x: locul permis de sandbox, ales înainte de orice scriere
    if (!base) { os_log(gg_pcq_log(),"GG_PCQ fără-loc %{public}s frag=%{public}s (sandbox-ul nu permite scrierea în cache)",key.UTF8String,f.name.UTF8String?:"-"); return; }
    NSString *dst=[base stringByAppendingPathComponent:key];
    NSFileManager *fm=NSFileManager.defaultManager; if ([fm fileExistsAtPath:dst]) return;
    NSString *tmp=[base stringByAppendingPathComponent:[NSString stringWithFormat:@".%@.%d",key,getpid()]];
    m[@"bundle"]=NSBundle.mainBundle.bundleIdentifier?:@""; m[@"process"]=NSProcessInfo.processInfo.processName?:@"";
    m[@"cacheDir"]=[NSString stringWithUTF8String:cd]; m[@"seenAfterSec"]=@(after); m[@"created"]=[NSDate date]; m[@"airVers"]=@[@2,@9,@4,@0];
    NSError *e=nil; BOOL ok=[fm createDirectoryAtPath:tmp withIntermediateDirectories:YES attributes:nil error:&e]
        && [va writeToFile:[tmp stringByAppendingPathComponent:@"v.air"] options:0 error:&e]
        && [fa writeToFile:[tmp stringByAppendingPathComponent:@"f.air"] options:0 error:&e]
        && [m writeToURL:[NSURL fileURLWithPath:[tmp stringByAppendingPathComponent:@"desc.plist"]] error:&e]
        && [fm moveItemAtPath:tmp toPath:dst error:&e];
    if (!ok) [fm removeItemAtPath:tmp error:nil];
    os_log(gg_pcq_log(),"GG_PCQ %{public}s %{public}s frag=%{public}s err=%{public}s",ok?"scris":"EȘEC",key.UTF8String,f.name.UTF8String?:"-",e?e.localizedDescription.UTF8String:"-");
}
static unsigned gg_cap_begin(MTLRenderPipelineDescriptor *orig, MTLRenderPipelineDescriptor *lowered, NSUInteger flags) {
    static dispatch_once_t o; dispatch_once(&o,^{ ggCapDone=[NSMutableSet new]; ggPcqSeen=[NSMutableSet new]; ggCapLock=[NSLock new]; });
    unsigned seq=atomic_fetch_add(&ggCapSeq,1)+1; os_log_t l=gg_cap_log();
    if (l) os_log(l,"GG_PCAP %u BEGIN lowered=%d frag=%{public}s",seq,lowered.fragmentFunction!=orig.fragmentFunction,orig.fragmentFunction.name.UTF8String?:"-");
    if (gg_pcq_on() && orig.vertexFunction && orig.fragmentFunction) {
        MTLRenderPipelineDescriptor *keep=[orig copy];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,2*NSEC_PER_SEC),dispatch_get_global_queue(QOS_CLASS_UTILITY,0),^{
            [ggCapLock lock]; BOOL done=[ggCapDone containsObject:@(seq)]; [ggCapLock unlock]; if (done) return;
            @autoreleasepool { gg_pcq_write(keep,flags,2.0); }
        });
    }
    return seq;
}
static void gg_cap_end(unsigned seq, double dt, int ok, NSError *e) {
    if (!seq) return;
    [ggCapLock lock]; [ggCapDone addObject:@(seq)]; [ggCapLock unlock];
    os_log_t l=gg_cap_log(); if (l) os_log(l,"GG_PCAP %u END ok=%d ms=%.0f err=%{public}s",seq,ok,dt*1000,e?e.localizedDescription.UTF8String:"-");
}

static void deviceHooks(Class c) { @synchronized(FBState.class) {
    if(!c || objc_getAssociatedObject(c,&deviceHooksKey))return;
    objc_setAssociatedObject(c,&deviceHooksKey,@YES,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    SEL options=@selector(newRenderPipelineStateWithDescriptor:options:reflection:error:);
    IMP optionsIMP=gg_original_imp(c,options);
    id (^create)(id,id,NSUInteger,id *,NSError **)=^id(id d,id desc,NSUInteger flags,id *reflection,NSError **error){
                MTLRenderPipelineDescriptor *lowered=[desc copy];
        lowered.fragmentFunction=FBFramebufferFunction(lowered.fragmentFunction,lowered.rasterSampleCount,error);
        if([desc fragmentFunction] && !lowered.fragmentFunction)return nil;
        if(lowered.fragmentFunction!=[desc fragmentFunction]) {
            lowered.vertexFunction=FBFramebufferVertexFunction(lowered.vertexFunction,error);
            if([desc vertexFunction] && !lowered.vertexFunction)return nil;
        }
        MTLRenderPipelineReflection *internal=nil;
        unsigned gseq=gg_cap_begin(desc,lowered,flags);
        CFAbsoluteTime gt0=CFAbsoluteTimeGetCurrent();
        id ps=((FBNewPipeline)optionsIMP)(d,options,lowered,flags|MTLPipelineOptionArgumentInfo,&internal,error);
        gg_cap_end(gseq,CFAbsoluteTimeGetCurrent()-gt0,ps!=nil,error?*error:nil);
        record(ps,internal);
        if(ps && lowered.fragmentFunction!=[desc fragmentFunction]) {
            NSDictionary *info=objc_getAssociatedObject(ps,&pipelineKey);
            NSUInteger count=[info[@"bindings"] count];
            fprintf(stderr,"GG_KEPLER_LOWERED name=%s bindings=%lu\n",
                lowered.fragmentFunction.name.UTF8String,(unsigned long)count);
            if(!count) {
                if(error)*error=[NSError errorWithDomain:@"GGKeplerFramebuffer" code:10
                    userInfo:@{NSLocalizedDescriptionKey:@"Lowered function has no reflected attachment binding"}];
                return nil;
            }
            atomic_fetch_add(&ggPipelines,1);
        }
        if(reflection)*reflection=internal;return ps;
    };
    hook(c,options,^id(id d,id desc,NSUInteger flags,id *reflection,NSError **error) __attribute__((ns_returns_retained)) {return create(d,desc,flags,reflection,error);});
    SEL s=@selector(newRenderPipelineStateWithDescriptor:error:);
    hook(c,s,^id(id d,id desc,NSError **error) __attribute__((ns_returns_retained)) {return create(d,desc,0,NULL,error);});
    s=@selector(newRenderPipelineStateWithDescriptor:completionHandler:);
    hook(c,s,^(id d,MTLRenderPipelineDescriptor *desc,void (^completion)(id,NSError *)) {
        MTLRenderPipelineDescriptor *copy=[desc copy];
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT,0),^{
            NSError *error=nil;id ps=create(d,copy,0,NULL,&error);completion(ps,error);
        });
    });
    s=@selector(newRenderPipelineStateWithDescriptor:options:completionHandler:);
    hook(c,s,^(id d,MTLRenderPipelineDescriptor *desc,NSUInteger flags,void (^completion)(id,id,NSError *)) {
        MTLRenderPipelineDescriptor *copy=[desc copy];
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT,0),^{
            NSError *error=nil;id reflection=nil;id ps=create(d,copy,flags,&reflection,&error);completion(ps,reflection,error);
        });
    });

    s=@selector(newCommandQueue);IMP p=gg_original_imp(c,s);
    hook(c,s,^id(id device) __attribute__((ns_returns_retained)) {id queue=((FBNewQueue)p)(device,s);if(queue)queueHooks(object_getClass(queue));return queue;});
    s=@selector(newCommandQueueWithMaxCommandBufferCount:);p=gg_original_imp(c,s);
    hook(c,s,^id(id device,NSUInteger count) __attribute__((ns_returns_retained)) {id queue=((FBNewQueueCount)p)(device,s,count);if(queue)queueHooks(object_getClass(queue));return queue;});
}}

static _Atomic int ggKeplerState=0;
static void gg_install_class(Class c) {
    if (!c || getenv("GG_KEPLER_DISABLE")) return;
    const char *name=class_getName(c);
    if (!name || strcmp(name,"NVMTLDevice")) return;
    int expected=0;
    if (!atomic_compare_exchange_strong(&ggKeplerState,&expected,1)) return;
    @autoreleasepool {
        @try {
            deviceHooks(c);
            atomic_store(&ggKeplerState,2);
            fprintf(stderr,"GG_KEPLER_ENCODER_HOOKS %s\n",name);
        } @catch(NSException *e) {
            atomic_store(&ggKeplerState,-1);
            fprintf(stderr,"GG_KEPLER_INSTALL_EXCEPTION %s: %s\n",e.name.UTF8String,e.reason.UTF8String);
        }
    }
}
static void gg_will_initialize(void *context, Class c) {
    (void)context;
    gg_install_class(c);
}
int gg_kepler_ready(void) { return atomic_load(&ggKeplerState)==2; }
void gg_kepler_stats(void) {
    fprintf(stderr,"GG_KEPLER_STATS pipelines=%u bindings=%u\n",
        atomic_load(&ggPipelines),atomic_load(&ggBindings));
}
int gg_register_lifecycle(void) {
    if (getenv("GG_KEPLER_DISABLE")) return 0;
    typedef void (*RegisterFn)(void (*)(void *,Class),void *);
    RegisterFn reg=(RegisterFn)dlsym(RTLD_DEFAULT,"_objc_addWillInitializeClassFunc");
    if(reg){reg(gg_will_initialize,NULL);fprintf(stderr,"GG_KEPLER_LIFECYCLE_REGISTERED\n");}
    else fprintf(stderr,"GG_KEPLER_LIFECYCLE_UNAVAILABLE\n");
    gg_install_class(objc_lookUpClass("NVMTLDevice"));
    return reg != NULL;
}
unsigned gg_probe_bindings(void) { return atomic_load(&ggBindings); }
unsigned gg_probe_pipelines(void) { return atomic_load(&ggPipelines); }
