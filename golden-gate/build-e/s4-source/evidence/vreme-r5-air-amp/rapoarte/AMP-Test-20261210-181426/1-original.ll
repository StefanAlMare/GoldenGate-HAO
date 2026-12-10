; ModuleID = 'test'
source_filename = "test"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64-apple-macosx10.15.0"

%struct.Out = type { <4 x float>, <2 x float> }
%struct._texture_2d_t = type opaque

@views = internal addrspace(2) constant [2 x <4 x float>] [<4 x float> <float 1.000000e+00, float 1.000000e+00, float 1.000000e+00, float 1.000000e+00>, <4 x float> zeroinitializer], align 16
@fc_amp = internal addrspace(2) global i8 0, align 1

; Function Attrs: nounwind
define %struct.Out @particle_quad_vert(<4 x float> addrspace(1)* noalias nocapture readonly %pos, i32 %amp, i32 %vid) #0 {
entry:
  %p = getelementptr inbounds <4 x float>, <4 x float> addrspace(1)* %pos, i32 %vid
  %v = load <4 x float>, <4 x float> addrspace(1)* %p, align 16
  %a = zext i32 %amp to i64
  %m = getelementptr inbounds [2 x <4 x float>], [2 x <4 x float>] addrspace(2)* @views, i64 0, i64 %a
  %w = load <4 x float>, <4 x float> addrspace(2)* %m, align 16
  %c = icmp eq i32 %amp, 0
  br i1 %c, label %one, label %two

one:                                              ; preds = %entry
  %r = fmul <4 x float> %v, %w
  br label %exit

two:                                              ; preds = %entry
  br label %exit

exit:                                             ; preds = %two, %one
  %x = phi <4 x float> [ %r, %one ], [ %v, %two ]
  %o = insertvalue %struct.Out undef, <4 x float> %x, 0
  ret %struct.Out %o
}

; Function Attrs: nounwind
define <4 x float> @custom_frag(<4 x float> %c, i32 %count, %struct._texture_2d_t addrspace(1)* nocapture readonly %tex, i16 zeroext %aid) #0 {
entry:
  %f = uitofp i32 %count to float
  %g = uitofp i16 %aid to float
  %h = fadd float %f, %g
  %s = insertelement <4 x float> %c, float %h, i32 3
  ret <4 x float> %s
}

; Function Attrs: nounwind
define %struct.Out @plain_vert(i32 %vid) #0 {
entry:
  ret %struct.Out zeroinitializer
}

attributes #0 = { nounwind }

!air.vertex = !{!0, !8}
!air.fragment = !{!11}
!air.version = !{!20}

!0 = !{%struct.Out (<4 x float> addrspace(1)*, i32, i32)* @particle_quad_vert, !1, !4}
!1 = !{!2, !3}
!2 = !{!"air.position", !"air.arg_type_name", !"float4", !"air.arg_name", !"position"}
!3 = !{!"air.vertex_output", !"generated(uv)", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!4 = !{!5, !6, !7}
!5 = !{i32 0, !"air.buffer", !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 1, !"air.arg_type_size", i32 16, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"float4", !"air.arg_name", !"pos"}
!6 = !{i32 1, !"air.amplification_id", !"air.arg_type_name", !"uint", !"air.arg_name", !"amp"}
!7 = !{i32 2, !"air.vertex_id", !"air.arg_type_name", !"uint", !"air.arg_name", !"vid"}
!8 = !{%struct.Out (i32)* @plain_vert, !1, !9}
!9 = !{!10}
!10 = !{i32 0, !"air.vertex_id", !"air.arg_type_name", !"uint", !"air.arg_name", !"vid"}
!11 = !{<4 x float> (<4 x float>, i32, %struct._texture_2d_t addrspace(1)*, i16)* @custom_frag, !12, !14}
!12 = !{!13}
!13 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!14 = !{!15, !16, !17, !18}
!15 = !{i32 0, !"air.fragment_input", !"user(locn0)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"c"}
!16 = !{i32 1, !"air.amplification_count", !"air.arg_type_name", !"uint", !"air.arg_name", !"count"}
!17 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"tex"}
!18 = !{i32 3, !"air.function_constant", !19, !"air.amplification_id", !"air.arg_type_name", !"ushort", !"air.arg_name", !"aid"}
!19 = !{i8 addrspace(2)* @fc_amp, !"bool", !"enable_vertex_amplification"}
!20 = !{i32 2, i32 3, i32 0}
