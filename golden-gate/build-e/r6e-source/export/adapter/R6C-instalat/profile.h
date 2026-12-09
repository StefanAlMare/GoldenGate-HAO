#ifndef GG_ABI_PROFILE_H
#define GG_ABI_PROFILE_H
#include <stddef.h>
#include <stdint.h>
#define GG_NEW_SIZE 736u
#define GG_OLD_SIZE 616u
#define GG_PREFIX 160u
#define GG_RESUME 176u
#define GG_GAP 16u
#define GG_NEW_FLAGS 224u
#define GG_OLD_FLAGS 208u
#define GG_NEW_VERTEX_FUNCTION 256u
#define GG_NEW_FRAGMENT_FUNCTION 264u
#define GG_NEW_VERTEX_DESCRIPTOR 272u
#define GG_OLD_VERTEX_DESCRIPTOR 256u
#define GG_COLOR_SIZE 8u
#define GG_RENDER_ENCODING "{MTLRenderPipelineDescriptorPrivate=\"attachments\"@\"MTLRenderPipelineColorAttachmentDescriptorArrayInternal\"\"rtBlendDescHash\"[8Q]\"depthAttachmentPixelFormat\"Q\"stencilAttachmentPixelFormat\"Q\"tessellationPartitionMode\"Q\"maxTessellationFactor\"Q\"tessellationFactorScaleEnabled\"c\"tessellationFactorFormat\"Q\"tessellationControlPointIndexType\"Q\"tessellationFactorStepFunction\"Q\"tessellationOutputWindingOrder\"Q\"postVertexDumpBufferIndex\"Q\"supportIndirectCommandBuffers\"c\"shaderValidation\"q\"shaderValidationState\"q\"textureWriteRoundingMode\"q\"\"(?=\"sampleCount\"Q\"rasterSampleCount\"Q)\"sampleMask\"Q\"\"(?=\"sampleCoverageHash\"I\"sampleCoverage\"f)\"paddingToRemove\"Q\"colorSampleCount\"Q\"\"(?=\"miscHash\"[2I]\"\"{?=\"alphaToCoverageEnabled\"b2\"alphaToOneEnabled\"b2\"rasterizationEnabled\"b1\"inputPrimitiveTopology\"b2\"private1\"b1\"depthStencilWriteDisabled\"b1\"openGLMode\"b1\"sampleCoverageInvert\"b1\"private5\"b1\"vertexAmplificationMode\"b1\"twoSideEnabled\"b1\"pointSizeOutputVS\"b1\"pointCoordLowerLeft\"b1\"pointSmoothEnabled\"b1\"clipDistanceEnableMask\"b8\"alphaTestFunc\"b3\"alphaTestEnabled\"b1\"logicOp\"b4\"logicOpEnabled\"b1\"forceResourceIndex\"b1\"forceSoftwareVertexFetch\"b1\"objectThreadgroupSizeIsMultipleOfThreadExecutionWidth\"b1\"meshThreadgroupSizeIsMultipleOfThreadExecutionWidth\"b1\"internalPipeline\"b1\"private9\"b6})\"vertexDepthCompareClampMask\"I\"fragmentDepthCompareClampMask\"I\"resourceIndex\"Q\"label\"@\"NSString\"\"vertexFunction\"@\"<MTLFunction>\"\"fragmentFunction\"@\"<MTLFunction>\"\"vertexDescriptor\"@\"MTLVertexDescriptorInternal\"\"objectFunction\"@\"<MTLFunction>\"\"meshFunction\"@\"<MTLFunction>\"\"objectThreadsPerThreadgroup_DO_NOT_USE_WILL_BE_REMOVED\"{?=\"width\"Q\"height\"Q\"depth\"Q}\"meshThreadsPerThreadgroup_DO_NOT_USE_WILL_BE_REMOVED\"{?=\"width\"Q\"height\"Q\"depth\"Q}\"maxPipelineChildren\"{?=\"width\"Q\"height\"Q\"depth\"Q}\"pipelineMemoryLength\"Q\"objectBuffers\"@\"MTLPipelineBufferDescriptorArrayInternal\"\"meshBuffers\"@\"MTLPipelineBufferDescriptorArrayInternal\"\"maxTotalThreadsPerObjectThreadgroup\"Q\"maxTotalThreadsPerMeshThreadgroup\"Q\"vertexBuffers\"@\"MTLPipelineBufferDescriptorArrayInternal\"\"fragmentBuffers\"@\"MTLPipelineBufferDescriptorArrayInternal\"\"driverCompilerOptions\"@\"NSDictionary\"\"gpuCompilerSPIOptions\"@\"NSDictionary\"\"pipelineLibrary\"@\"<MTLPipelineLibrary>\"\"pad0\"^v\"pad1\"^v\"pluginData\"@\"NSDictionary\"\"needsCustomBorderColorSamplers\"c\"maxVertexAmplificationCount\"I\"binaryArchives\"@\"NSArray\"\"compilerTimeoutInSeconds\"Q\"vertexLinkedFunctions\"@\"MTLLinkedFunctions\"\"fragmentLinkedFunctions\"@\"MTLLinkedFunctions\"\"objectLinkedFunctions\"@\"MTLLinkedFunctions\"\"meshLinkedFunctions\"@\"MTLLinkedFunctions\"\"vertexPreloadedLibraries\"@\"NSArray\"\"fragmentPreloadedLibraries\"@\"NSArray\"\"objectPreloadedLibraries\"@\"NSArray\"\"meshPreloadedLibraries\"@\"NSArray\"\"maxVertexStackCallDepth\"Q\"maxFragmentStackCallDepth\"Q\"supportAddingVertexBinaryFunctions\"c\"supportAddingFragmentBinaryFunctions\"c\"maxMeshStackCallDepth\"Q\"maxObjectStackCallDepth\"Q\"supportAddingMeshBinaryFunctions\"c\"supportAddingObjectBinaryFunctions\"c\"profileControl\"@\"MTLProfileControl\"\"explicitVisibilityGroupID\"I\"maxAccelerationStructureTraversalDepth\"Q\"requiredThreadsPerObjectThreadgroup\"{?=\"width\"Q\"height\"Q\"depth\"Q}\"requiredThreadsPerMeshThreadgroup\"{?=\"width\"Q\"height\"Q\"depth\"Q}\"name\"@\"NSString\"\"colorAttachmentMappingState\"q\"fragmentGlobalConstantsTag\"Q\"vertexGlobalConstantsTag\"Q\"meshGlobalConstantsTag\"Q\"objectGlobalConstantsTag\"Q\"tileGlobalConstantsTag\"Q}"
#define GG_COLOR_ENCODING "{MTLRenderPipelineAttachmentDescriptorPrivate=\"\"(?=\"\"{?=\"blendingEnabled\"b2\"rgbBlendOperation\"b3\"alphaBlendOperation\"b3\"sourceRGBBlendFactor\"b5\"sourceAlphaBlendFactor\"b5\"destinationRGBBlendFactor\"b5\"destinationAlphaBlendFactor\"b5\"writeMask\"b5\"logicOpEnabled\"b1\"logicOp\"b4\"pixelFormat\"b22}\"\"{?=\"bits\"Q})}"
#define GG_C_BLENDINGENABLED_BIT 0u
#define GG_C_BLENDINGENABLED_WIDTH 2u
#define GG_C_RGBBLENDOPERATION_BIT 2u
#define GG_C_RGBBLENDOPERATION_WIDTH 3u
#define GG_C_ALPHABLENDOPERATION_BIT 5u
#define GG_C_ALPHABLENDOPERATION_WIDTH 3u
#define GG_C_SOURCERGBBLENDFACTOR_BIT 8u
#define GG_C_SOURCERGBBLENDFACTOR_WIDTH 5u
#define GG_C_SOURCEALPHABLENDFACTOR_BIT 13u
#define GG_C_SOURCEALPHABLENDFACTOR_WIDTH 5u
#define GG_C_DESTINATIONRGBBLENDFACTOR_BIT 18u
#define GG_C_DESTINATIONRGBBLENDFACTOR_WIDTH 5u
#define GG_C_DESTINATIONALPHABLENDFACTOR_BIT 23u
#define GG_C_DESTINATIONALPHABLENDFACTOR_WIDTH 5u
#define GG_C_WRITEMASK_BIT 32u
#define GG_C_WRITEMASK_WIDTH 5u
#define GG_C_LOGICOPENABLED_BIT 37u
#define GG_C_LOGICOPENABLED_WIDTH 1u
#define GG_C_LOGICOP_BIT 38u
#define GG_C_LOGICOP_WIDTH 4u
#define GG_C_PIXELFORMAT_BIT 42u
#define GG_C_PIXELFORMAT_WIDTH 22u
#endif
