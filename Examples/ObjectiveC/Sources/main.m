#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
@import ThreeObjC;

static TSWScene *BuildScene(TSWMesh **outMesh) {
    TSWScene *scene = [[TSWScene alloc] init];
    [scene setBackgroundHex:0x101018];

    TSWBoxGeometry *boxGeometry = [[TSWBoxGeometry alloc] initWithWidth:1.4 height:1.4 depth:1.4];
    TSWMeshStandardMaterial *boxMaterial = [[TSWMeshStandardMaterial alloc] initWithColorHex:0x33ccff metalness:0.25 roughness:0.32];
    TSWMesh *box = [[TSWMesh alloc] initWithGeometry:boxGeometry material:boxMaterial];
    [box setPositionX:0 y:0 z:0];
    [box setRotationX:24 y:32 z:0];
    [scene addChild:box];
    if (outMesh) *outMesh = box;

    TSWSphereGeometry *sphereGeometry = [[TSWSphereGeometry alloc] initWithRadius:0.42 widthSegments:24 heightSegments:16];
    TSWMeshStandardMaterial *sphereMaterial = [[TSWMeshStandardMaterial alloc] initWithColorHex:0xffb347 metalness:0.1 roughness:0.4];
    TSWMesh *sphere = [[TSWMesh alloc] initWithGeometry:sphereGeometry material:sphereMaterial];
    [sphere setPositionX:1.35 y:0.35 z:0.2];
    [scene addChild:sphere];

    TSWAmbientLight *ambient = [[TSWAmbientLight alloc] initWithColorHex:0xffffff intensity:0.35];
    [scene addChild:ambient];
    TSWDirectionalLight *key = [[TSWDirectionalLight alloc] initWithColorHex:0xfff1df intensity:3.2];
    [key setPositionX:3.5 y:5.0 z:4.0];
    [scene addChild:key];
    TSWPointLight *fill = [[TSWPointLight alloc] initWithColorHex:0x7fb2ff intensity:24 distance:12 decay:2];
    [fill setPositionX:-3.0 y:1.5 z:2.5];
    [scene addChild:fill];

    TSWGroup *group = [[TSWGroup alloc] init];
    TSWCylinderGeometry *cylinderGeometry = [[TSWCylinderGeometry alloc] initWithRadiusTop:0.18 radiusBottom:0.18 height:1.8];
    TSWMeshPhysicalMaterial *cylinderMaterial = [[TSWMeshPhysicalMaterial alloc] initWithColorHex:0x88ddff metalness:0.1 roughness:0.2];
    [cylinderMaterial setClearcoat:1.0];
    [cylinderMaterial setIridescence:0.4];
    TSWMesh *cylinder = [[TSWMesh alloc] initWithGeometry:cylinderGeometry material:cylinderMaterial];
    [cylinder setPositionX:-1.5 y:0.0 z:0.0];
    [group addChild:cylinder];
    [scene addChild:group];

    TSWPlaneGeometry *floorGeometry = [[TSWPlaneGeometry alloc] initWithWidth:8.0 height:8.0];
    TSWMeshStandardMaterial *floorMaterial = [[TSWMeshStandardMaterial alloc] initWithColorHex:0x1a2233 metalness:0.0 roughness:0.9];
    TSWMesh *floor = [[TSWMesh alloc] initWithGeometry:floorGeometry material:floorMaterial];
    [floor setRotationX:-90.0 y:0.0 z:0.0];
    [floor setPositionX:0.0 y:-1.5 z:0.0];
    [scene addChild:floor];

    TSWHemisphereLight *hemisphere = [[TSWHemisphereLight alloc] initWithSkyColorHex:0xbfd6ff groundColorHex:0x20242c intensity:0.5];
    [scene addChild:hemisphere];
    TSWSpotLight *spot = [[TSWSpotLight alloc] initWithColorHex:0xffffff intensity:8.0 distance:20.0 angle:0.6 penumbra:0.4 decay:2.0];
    [spot setPositionX:2.0 y:4.0 z:3.0];
    [scene addChild:spot];

    TSWSky *sky = [[TSWSky alloc] init];
    [sky setScaleX:10000 y:10000 z:10000];
    (void)sky;

    TSWSimplexNoise *simplex = [[TSWSimplexNoise alloc] init];
    (void)[simplex noiseX:0.5 y:0.25];

    TSWPerspectiveCamera *passCamera = [[TSWPerspectiveCamera alloc] init];
    TSWSSAARenderPass *ssaaPass = [[TSWSSAARenderPass alloc] initWithScene:scene camera:passCamera];
    [ssaaPass setSampleLevel:2];
    [ssaaPass dispose];
    TSWTAARenderPass *taaPass = [[TSWTAARenderPass alloc] initWithScene:scene camera:passCamera];
    [taaPass setAccumulate:YES];
    [taaPass dispose];
    TSWLoftGeometry *loftGeometry = [[TSWLoftGeometry alloc] init];
    (void)loftGeometry;
    TSWDecalGeometry *decalGeometry = [[TSWDecalGeometry alloc] init];
    (void)decalGeometry;
    TSWDecalVertex *decalVertex = [[TSWDecalVertex alloc] init];
    (void)decalVertex;
    TSWGyroscope *gyroscope = [[TSWGyroscope alloc] init];
    (void)gyroscope;
    TSWSSAOShader *ssaoShader = [[TSWSSAOShader alloc] init];
    (void)ssaoShader;
    TSWSSAOBlurShader *ssaoBlurShader = [[TSWSSAOBlurShader alloc] init];
    (void)ssaoBlurShader;
    TSWSAOShader *saoShader = [[TSWSAOShader alloc] init];
    (void)saoShader;
    TSWMorphBlendMesh *morphMesh = [[TSWMorphBlendMesh alloc] init];
    (void)morphMesh;
    TSWGeometry *geometry = [[TSWGeometry alloc] init];
    TSWGeometry *mergedGeometry = [TSWBufferGeometryUtils mergeVertices:geometry tolerance:0.0001];
    (void)mergedGeometry;
    TSWEdgeSplitModifier *edgeSplit = [[TSWEdgeSplitModifier alloc] init];
    TSWGeometry *splitGeometry = [edgeSplit modify:geometry cutOffAngle:1.0 tryKeepNormals:YES];
    (void)splitGeometry;
    TSWTessellateModifier *tessellate = [[TSWTessellateModifier alloc] init];
    TSWGeometry *tessellatedGeometry = [tessellate modify:geometry];
    (void)tessellatedGeometry;
    TSWSelectionBox *selectionBox = [[TSWSelectionBox alloc] initWithCamera:passCamera scene:scene];
    (void)selectionBox;
    TSWLineSegmentsGeometry *lineGeometry = [[TSWLineSegmentsGeometry alloc] init];
    (void)lineGeometry;
    TSWWireframeGeometry2 *wireframe2 = [[TSWWireframeGeometry2 alloc] initWithGeometry:geometry];
    (void)wireframe2;
    TSWSkyGeometry *skyGeometry = [[TSWSkyGeometry alloc] init];
    (void)skyGeometry;
    TSWGeometry *compressed = [[TSWGeometry alloc] init];
    [TSWGeometryCompressionUtils compressNormals:compressed encodeMethod:@"OCT1Byte"];
    (void)compressed;
    TSWIESLoader *iesLoader = [[TSWIESLoader alloc] init];
    (void)iesLoader;
    TSWSkeletonRetargetOptions *retargetOptions = [[TSWSkeletonRetargetOptions alloc] init];
    (void)retargetOptions;
    TSWBVHLoader *bvhLoader = [[TSWBVHLoader alloc] init];
    (void)bvhLoader;
    TSWTubePainter *tubePainter = [[TSWTubePainter alloc] init];
    (void)tubePainter;
    TSWToonShader1 *toonShader = [[TSWToonShader1 alloc] init];
    (void)toonShader;
    TSWSceneOptimizer *sceneOptimizer = [[TSWSceneOptimizer alloc] initWithScene:scene];
    (void)sceneOptimizer;
    TSWPoissonDenoiseShader *denoiseShader = [[TSWPoissonDenoiseShader alloc] init];
    (void)denoiseShader;
    TSWBokehDepthShader *bokehDepthShader = [[TSWBokehDepthShader alloc] init];
    (void)bokehDepthShader;
    TSWOffscreenRenderer *effectRenderer = [[TSWOffscreenRenderer alloc] initWithWidth:64 height:64];
    TSWParallaxBarrierEffect *parallaxEffect = [[TSWParallaxBarrierEffect alloc] initWithRenderer:effectRenderer];
    (void)parallaxEffect;
    TSWAnaglyphEffect *anaglyphEffect = [[TSWAnaglyphEffect alloc] initWithRenderer:effectRenderer width:64 height:64];
    (void)anaglyphEffect;
    TSWKSPLATLoader *ksplatLoader = [[TSWKSPLATLoader alloc] init];
    (void)ksplatLoader;
    TSWTileCreasedNormalsPlugin *tilePlugin = [[TSWTileCreasedNormalsPlugin alloc] initWithCreaseAngle:0.5f];
    (void)tilePlugin;
    NSArray<TSWLightProbeGridReplacement *> *sunReplacements = [TSWLightProbeGridUtils replaceSunLights:scene];
    (void)sunReplacements;
    TSWColor *kelvinColor = [[TSWColor alloc] init];
    [TSWColorUtils setKelvin:kelvinColor kelvin:6500];
    (void)kelvinColor;
    NSArray<NSNumber *> *sortedNumbers = [TSWSortUtils radixSortNumbers:@[@5, @1, @3] reversed:NO];
    (void)sortedNumbers;
    TSWTeapotGeometry *teapotGeometry = [[TSWTeapotGeometry alloc] init];
    (void)teapotGeometry;
    TSWReflectorOptions *reflectorOptions = [[TSWReflectorOptions alloc] init];
    TSWReflector *reflector = [[TSWReflector alloc] initWithGeometry:[[TSWBufferGeometry alloc] init] options:reflectorOptions];
    (void)reflector;
    TSWRefractorOptions *refractorOptions = [[TSWRefractorOptions alloc] init];
    TSWRefractor *refractor = [[TSWRefractor alloc] initWithGeometry:[[TSWBufferGeometry alloc] init] options:refractorOptions];
    (void)refractor;
    TSWWaterOptions *waterOptions = [[TSWWaterOptions alloc] init];
    TSWWater *water = [[TSWWater alloc] initWithGeometry:[[TSWBufferGeometry alloc] init] options:waterOptions];
    (void)water;
    TSWSSRShader *ssrShader = [[TSWSSRShader alloc] init]; (void)ssrShader;
    TSWSSRDepthShader *ssrDepthShader = [[TSWSSRDepthShader alloc] init]; (void)ssrDepthShader;
    TSWSSRBlurShader *ssrBlurShader = [[TSWSSRBlurShader alloc] init]; (void)ssrBlurShader;
    TSWGTAOShader *gtaoShader = [[TSWGTAOShader alloc] init]; (void)gtaoShader;
    TSWGTAODepthShader *gtaoDepthShader = [[TSWGTAODepthShader alloc] init]; (void)gtaoDepthShader;
    TSWGTAOBlendShader *gtaoBlendShader = [[TSWGTAOBlendShader alloc] init]; (void)gtaoBlendShader;
    TSWWorkerPool *workerPool = [[TSWWorkerPool alloc] initWithPool:2]; (void)workerPool;
    TSWLensflareElement *flareElement = [[TSWLensflareElement alloc] initWithTexture:[[TSWTexture alloc] init] size:64 distance:0]; (void)flareElement;
    TSWBenchGenerator *benchGenerator = [[TSWBenchGenerator alloc] init]; (void)benchGenerator;
    TSWHydrantGenerator *hydrantGenerator = [[TSWHydrantGenerator alloc] init]; (void)hydrantGenerator;
    TSWStreetlightGenerator *streetlightGenerator = [[TSWStreetlightGenerator alloc] init]; (void)streetlightGenerator;
    TSWTrafficlightGenerator *trafficlightGenerator = [[TSWTrafficlightGenerator alloc] init]; (void)trafficlightGenerator;
    TSWTrashcanGenerator *trashcanGenerator = [[TSWTrashcanGenerator alloc] init]; (void)trashcanGenerator;
    TSWSidewalkGenerator *sidewalkGenerator = [[TSWSidewalkGenerator alloc] init]; (void)sidewalkGenerator;
    TSWStreetTreeGenerator *streetTreeGenerator = [[TSWStreetTreeGenerator alloc] init]; (void)streetTreeGenerator;
    TSWVolumeRenderShader1 *volumeRenderShader = [[TSWVolumeRenderShader1 alloc] init]; (void)volumeRenderShader;
    TSWSMAAEdgesShader *smaaEdgesShader = [[TSWSMAAEdgesShader alloc] init]; (void)smaaEdgesShader;
    TSWSMAAWeightsShader *smaaWeightsShader = [[TSWSMAAWeightsShader alloc] init]; (void)smaaWeightsShader;
    TSWSMAABlendShader *smaaBlendShader = [[TSWSMAABlendShader alloc] init]; (void)smaaBlendShader;
    TSWWater2Options *water2Options = [[TSWWater2Options alloc] init];
    TSWWater2 *water2 = [[TSWWater2 alloc] initWithGeometry:[[TSWBufferGeometry alloc] init] options:water2Options];
    (void)water2;
    TSWReflectorForSSRPassOptions *ssrReflectorOptions = [[TSWReflectorForSSRPassOptions alloc] init];
    TSWReflectorForSSRPass *ssrReflector = [[TSWReflectorForSSRPass alloc] initWithGeometry:[[TSWBufferGeometry alloc] init] options:ssrReflectorOptions];
    (void)ssrReflector;
    TSWSculptorUtils *sculptorUtils = [[TSWSculptorUtils alloc] init]; (void)sculptorUtils;
    (void)[TSWWebGL isWebGL2Available];
    (void)[TSWWebGPU isAvailable];
    TSWRenderableObject *renderableObject = [[TSWRenderableObject alloc] init]; (void)renderableObject;
    TSWRenderableFace *renderableFace = [[TSWRenderableFace alloc] init]; (void)renderableFace;
    TSWRenderableVertex *renderableVertex = [[TSWRenderableVertex alloc] init]; (void)renderableVertex;
    TSWRenderableLine *renderableLine = [[TSWRenderableLine alloc] init]; (void)renderableLine;
    TSWRenderableSprite *renderableSprite = [[TSWRenderableSprite alloc] init]; (void)renderableSprite;
    TSWVOXChunk *voxChunk = [[TSWVOXChunk alloc] init];
    TSWVOXMesh *voxMesh = [[TSWVOXMesh alloc] initWithChunk:voxChunk]; (void)voxMesh;
    TSWVOXData3DTexture *voxTexture = [[TSWVOXData3DTexture alloc] initWithChunk:voxChunk]; (void)voxTexture;
    TSWSkyMesh *skyMesh = [[TSWSkyMesh alloc] init]; (void)skyMesh;
    TSWWaterMeshOptions *waterMeshOptions = [[TSWWaterMeshOptions alloc] init];
    TSWWaterMesh *waterMesh = [[TSWWaterMesh alloc] initWithGeometry:[[TSWBufferGeometry alloc] init] options:waterMeshOptions]; (void)waterMesh;
    TSWWater2MeshOptions *water2MeshOptions = [[TSWWater2MeshOptions alloc] init];
    TSWWater2Mesh *water2Mesh = [[TSWWater2Mesh alloc] initWithGeometry:[[TSWBufferGeometry alloc] init] options:water2MeshOptions]; (void)water2Mesh;
    TSWFace *convexFace = [[TSWFace alloc] init]; (void)convexFace;
    TSWHalfEdge *convexEdge = [[TSWHalfEdge alloc] initWithVertex:[[TSWVertexNode alloc] init] face:convexFace]; (void)convexEdge;
    TSWVertexNode *convexVertex = [[TSWVertexNode alloc] init]; (void)convexVertex;
    TSWVertexList *convexList = [[TSWVertexList alloc] init]; (void)convexList;
    TSWProjector *projector = [[TSWProjector alloc] init]; (void)projector;
    TSWMatrix3 *matrix3 = [[TSWMatrix3 alloc] init]; (void)matrix3;
    TSWBox2 *box2 = [[TSWBox2 alloc] init]; (void)box2;
    TSWLODLevel *lodLevel = [[TSWLODLevel alloc] init]; (void)lodLevel;
    TSWOBB *obb = [[TSWOBB alloc] init]; (void)obb;
    TSWEvent *event = [[TSWEvent alloc] initWithType:@"message"]; (void)event;
    TSWLayers *layers = [[TSWLayers alloc] init]; (void)layers;
    (void)[TSWDataUtils toHalfFloat:1.0f];
    (void)[TSWEarcut triangulate:@[@0.0f, @0.0f, @1.0f, @0.0f, @0.0f, @1.0f] holeIndices:@[] dim:2];
    TSWColorHSV *hsv = [[TSWColorHSV alloc] initWithH:0 s:1 v:1]; (void)hsv;
    (void)[TSWColorConverter getHSV:[[TSWColor alloc] init] target:hsv];
    (void)TSWCache.enabled;
    TSWFrustum *frustum = [[TSWFrustum alloc] init]; (void)frustum;
    TSWLine3 *line3 = [[TSWLine3 alloc] init]; (void)line3;
    (void)[TSWGeometryUtils gosperSize:1.0f];
    TSWLoadingManager *loadingManager = [[TSWLoadingManager alloc] init]; (void)loadingManager;
    TSWMatrix2 *matrix2 = [[TSWMatrix2 alloc] init]; (void)matrix2;
    TSWCylindrical *cylindrical = [[TSWCylindrical alloc] init]; (void)cylindrical;
    TSWSpherical *spherical = [[TSWSpherical alloc] init]; (void)spherical;
    TSWTriangle *triangle = [[TSWTriangle alloc] init]; (void)triangle;
    TSWCapsule *capsule = [[TSWCapsule alloc] init]; (void)capsule;
    TSWLut *lut = [[TSWLut alloc] init]; (void)lut;
    TSWSphericalHarmonics3 *sh = [[TSWSphericalHarmonics3 alloc] init]; (void)sh;
    TSWImprovedNoise *improvedNoise = [[TSWImprovedNoise alloc] init]; (void)improvedNoise;
    TSWTextureMipmap *mipmap = [[TSWTextureMipmap alloc] init]; (void)mipmap;
    TSWGeometryGroup *geometryGroup = [[TSWGeometryGroup alloc] init]; (void)geometryGroup;
    TSWDrawRange *drawRange = [[TSWDrawRange alloc] init]; (void)drawRange;
    TSWCSMFrustum *csmFrustum = [[TSWCSMFrustum alloc] init]; (void)csmFrustum;
    TSWGroundedSkybox *groundedSkybox = [[TSWGroundedSkybox alloc] init]; (void)groundedSkybox;
    TSWReflectorShader *reflectorShader = [[TSWReflectorShader alloc] init]; (void)reflectorShader;
    TSWRefractorShader *refractorShader = [[TSWRefractorShader alloc] init]; (void)refractorShader;
    TSWRoomEnvironment *roomEnvironment = [[TSWRoomEnvironment alloc] init]; (void)roomEnvironment;
    TSWTextureHelper *textureHelper = [[TSWTextureHelper alloc] init]; (void)textureHelper;
    TSWLDrawUtils *ldrawUtils = [[TSWLDrawUtils alloc] init]; (void)ldrawUtils;
    (void)[TSWSkyShader name];
    TSWOctree *octree = [[TSWOctree alloc] init]; (void)octree;
    TSWOctreeHelper *octreeHelper = [[TSWOctreeHelper alloc] initWithOctree:octree color:[[TSWColor alloc] init]]; (void)octreeHelper;
    TSWLightProbeHelper *lightProbeHelper = [[TSWLightProbeHelper alloc] init]; (void)lightProbeHelper;
    TSWPositionalAudioHelper *audioHelper = [[TSWPositionalAudioHelper alloc] init]; (void)audioHelper;
    TSWShadowMapViewer *shadowMapViewer = [[TSWShadowMapViewer alloc] init]; (void)shadowMapViewer;
    TSWNURBSCurve *nurbsCurve = [[TSWNURBSCurve alloc] init]; (void)nurbsCurve;
    TSWNURBSSurface *nurbsSurface = [[TSWNURBSSurface alloc] init]; (void)nurbsSurface;
    TSWNURBSVolume *nurbsVolume = [[TSWNURBSVolume alloc] init]; (void)nurbsVolume;
    TSWShapePath *shapePath = [[TSWShapePath alloc] init]; (void)shapePath;
    TSWRaycaster *raycaster = [[TSWRaycaster alloc] init]; (void)raycaster;
    TSWIntersection *intersection = [[TSWIntersection alloc] init]; (void)intersection;
    TSWRenderTargetTexture *renderTargetTexture = [[TSWRenderTargetTexture alloc] initWithWidth:16 height:16 depth:1]; (void)renderTargetTexture;
    TSWRenderTarget *renderTarget = [[TSWRenderTarget alloc] initWithWidth:16 height:16 depth:1]; (void)renderTarget;
    TSWInterleavedBuffer *interleavedBuffer = [[TSWInterleavedBuffer alloc] init]; (void)interleavedBuffer;
    TSWInstancedInterleavedBuffer *instancedInterleaved = [[TSWInstancedInterleavedBuffer alloc] initWithValues:@[@0.0f, @1.0f] stride:3 meshPerAttribute:2]; (void)instancedInterleaved;
    TSWInterleavedBufferAttribute *interleavedAttribute = [[TSWInterleavedBufferAttribute alloc] initWithBuffer:interleavedBuffer itemSize:3 offset:0 normalized:NO]; (void)interleavedAttribute;
    TSWGLBufferAttribute *glBufferAttribute = [[TSWGLBufferAttribute alloc] init]; (void)glBufferAttribute;
    TSWInstancedBufferAttribute *instancedAttribute = [[TSWInstancedBufferAttribute alloc] initWithValues:@[@0.0f] itemSize:1 normalized:NO meshPerAttribute:2]; (void)instancedAttribute;
    TSWFloat16BufferAttribute *float16Attribute = [[TSWFloat16BufferAttribute alloc] initWithValues:@[@0] itemSize:1 normalized:NO]; (void)float16Attribute;
    TSWInt8BufferAttribute *int8Attribute = [[TSWInt8BufferAttribute alloc] initWithValues:@[@1] itemSize:1 normalized:NO]; (void)int8Attribute;
    TSWUint8BufferAttribute *uint8Attribute = [[TSWUint8BufferAttribute alloc] initWithValues:@[@1] itemSize:1 normalized:NO]; (void)uint8Attribute;
    TSWUint8ClampedBufferAttribute *clampedAttribute = [[TSWUint8ClampedBufferAttribute alloc] initWithValues:@[@1.0f] itemSize:1 normalized:NO]; (void)clampedAttribute;
    TSWInt16BufferAttribute *int16Attribute = [[TSWInt16BufferAttribute alloc] initWithValues:@[@1] itemSize:1 normalized:NO]; (void)int16Attribute;
    TSWUint16BufferAttribute *uint16Attribute = [[TSWUint16BufferAttribute alloc] initWithValues:@[@1] itemSize:1 normalized:NO]; (void)uint16Attribute;
    TSWInt32BufferAttribute *int32Attribute = [[TSWInt32BufferAttribute alloc] initWithValues:@[@1] itemSize:1 normalized:NO]; (void)int32Attribute;
    TSWUint32BufferAttribute *uint32Attribute = [[TSWUint32BufferAttribute alloc] initWithValues:@[@1] itemSize:1 normalized:NO]; (void)uint32Attribute;
    // Postprocessing shader facades
    TSWACESFilmicToneMappingShader *aCESFilmicToneMappingShaderFacade = [[TSWACESFilmicToneMappingShader alloc] init]; (void)aCESFilmicToneMappingShaderFacade;
    TSWAfterimageShader *afterimageShaderFacade = [[TSWAfterimageShader alloc] init]; (void)afterimageShaderFacade;
    TSWBasicShader *basicShaderFacade = [[TSWBasicShader alloc] init]; (void)basicShaderFacade;
    TSWBleachBypassShader *bleachBypassShaderFacade = [[TSWBleachBypassShader alloc] init]; (void)bleachBypassShaderFacade;
    TSWBlendShader *blendShaderFacade = [[TSWBlendShader alloc] init]; (void)blendShaderFacade;
    TSWBokehShader *bokehShaderFacade = [[TSWBokehShader alloc] init]; (void)bokehShaderFacade;
    TSWBrightnessContrastShader *brightnessContrastShaderFacade = [[TSWBrightnessContrastShader alloc] init]; (void)brightnessContrastShaderFacade;
    TSWColorCorrectionShader *colorCorrectionShaderFacade = [[TSWColorCorrectionShader alloc] init]; (void)colorCorrectionShaderFacade;
    TSWColorifyShader *colorifyShaderFacade = [[TSWColorifyShader alloc] init]; (void)colorifyShaderFacade;
    TSWConvolutionShader *convolutionShaderFacade = [[TSWConvolutionShader alloc] init]; (void)convolutionShaderFacade;
    TSWCopyShader *copyShaderFacade = [[TSWCopyShader alloc] init]; (void)copyShaderFacade;
    TSWDOFMipMapShader *dOFMipMapShaderFacade = [[TSWDOFMipMapShader alloc] init]; (void)dOFMipMapShaderFacade;
    TSWDigitalGlitch *digitalGlitchFacade = [[TSWDigitalGlitch alloc] init]; (void)digitalGlitchFacade;
    TSWDotScreenShader *dotScreenShaderFacade = [[TSWDotScreenShader alloc] init]; (void)dotScreenShaderFacade;
    TSWExposureShader *exposureShaderFacade = [[TSWExposureShader alloc] init]; (void)exposureShaderFacade;
    TSWFXAAShader *fXAAShaderFacade = [[TSWFXAAShader alloc] init]; (void)fXAAShaderFacade;
    TSWFilmShader *filmShaderFacade = [[TSWFilmShader alloc] init]; (void)filmShaderFacade;
    TSWFocusShader *focusShaderFacade = [[TSWFocusShader alloc] init]; (void)focusShaderFacade;
    TSWFreiChenShader *freiChenShaderFacade = [[TSWFreiChenShader alloc] init]; (void)freiChenShaderFacade;
    TSWGammaCorrectionShader *gammaCorrectionShaderFacade = [[TSWGammaCorrectionShader alloc] init]; (void)gammaCorrectionShaderFacade;
    TSWHalftoneShader *halftoneShaderFacade = [[TSWHalftoneShader alloc] init]; (void)halftoneShaderFacade;
    TSWHorizontalBlurShader *horizontalBlurShaderFacade = [[TSWHorizontalBlurShader alloc] init]; (void)horizontalBlurShaderFacade;
    TSWHorizontalTiltShiftShader *horizontalTiltShiftShaderFacade = [[TSWHorizontalTiltShiftShader alloc] init]; (void)horizontalTiltShiftShaderFacade;
    TSWHueSaturationShader *hueSaturationShaderFacade = [[TSWHueSaturationShader alloc] init]; (void)hueSaturationShaderFacade;
    TSWKaleidoShader *kaleidoShaderFacade = [[TSWKaleidoShader alloc] init]; (void)kaleidoShaderFacade;
    TSWLuminosityHighPassShader *luminosityHighPassShaderFacade = [[TSWLuminosityHighPassShader alloc] init]; (void)luminosityHighPassShaderFacade;
    TSWLuminosityShader *luminosityShaderFacade = [[TSWLuminosityShader alloc] init]; (void)luminosityShaderFacade;
    TSWMirrorShader *mirrorShaderFacade = [[TSWMirrorShader alloc] init]; (void)mirrorShaderFacade;
    TSWNormalMapShader *normalMapShaderFacade = [[TSWNormalMapShader alloc] init]; (void)normalMapShaderFacade;
    TSWOutputShader *outputShaderFacade = [[TSWOutputShader alloc] init]; (void)outputShaderFacade;
    TSWRGBShiftShader *rGBShiftShaderFacade = [[TSWRGBShiftShader alloc] init]; (void)rGBShiftShaderFacade;
    TSWSepiaShader *sepiaShaderFacade = [[TSWSepiaShader alloc] init]; (void)sepiaShaderFacade;
    TSWSobelOperatorShader *sobelOperatorShaderFacade = [[TSWSobelOperatorShader alloc] init]; (void)sobelOperatorShaderFacade;
    TSWTechnicolorShader *technicolorShaderFacade = [[TSWTechnicolorShader alloc] init]; (void)technicolorShaderFacade;
    TSWTriangleBlurShader *triangleBlurShaderFacade = [[TSWTriangleBlurShader alloc] init]; (void)triangleBlurShaderFacade;
    TSWUnpackDepthRGBAShader *unpackDepthRGBAShaderFacade = [[TSWUnpackDepthRGBAShader alloc] init]; (void)unpackDepthRGBAShaderFacade;
    TSWVelocityShader *velocityShaderFacade = [[TSWVelocityShader alloc] init]; (void)velocityShaderFacade;
    TSWVerticalBlurShader *verticalBlurShaderFacade = [[TSWVerticalBlurShader alloc] init]; (void)verticalBlurShaderFacade;
    TSWVerticalTiltShiftShader *verticalTiltShiftShaderFacade = [[TSWVerticalTiltShiftShader alloc] init]; (void)verticalTiltShiftShaderFacade;
    TSWVignetteShader *vignetteShaderFacade = [[TSWVignetteShader alloc] init]; (void)vignetteShaderFacade;
    TSWVolumeShader *volumeShaderFacade = [[TSWVolumeShader alloc] init]; (void)volumeShaderFacade;
    TSWWaterRefractionShader *waterRefractionShaderFacade = [[TSWWaterRefractionShader alloc] init]; (void)waterRefractionShaderFacade;
    TSWUniformsGroup *uniformsGroup = [[TSWUniformsGroup alloc] init]; (void)uniformsGroup;
    TSWVignetteShader *vignetteShader = [[TSWVignetteShader alloc] init]; (void)vignetteShader;
    TSWSubsurfaceScatteringShader *subsurfaceShader = [[TSWSubsurfaceScatteringShader alloc] init]; (void)subsurfaceShader;
    TSWLensflare *lensflare = [[TSWLensflare alloc] init];
    [lensflare addElement:[[TSWLensflareElement alloc] initWithTexture:[[TSWTexture alloc] init] size:128 distance:0.5f]];
    (void)lensflare;
    TSWTreeGenerator *treeGenerator = [[TSWTreeGenerator alloc] init]; (void)treeGenerator;
    TSWTerrainGenerator *terrainGenerator = [[TSWTerrainGenerator alloc] init]; (void)terrainGenerator;
    TSWForestGenerator *forestGenerator = [[TSWForestGenerator alloc] init]; (void)forestGenerator;
    TSWCarGenerator *carGenerator = [[TSWCarGenerator alloc] init]; (void)carGenerator;
    TSWPersonGenerator *personGenerator = [[TSWPersonGenerator alloc] init]; (void)personGenerator;
    TSWSkyscraperGenerator *skyscraperGenerator = [[TSWSkyscraperGenerator alloc] init]; (void)skyscraperGenerator;
    TSWCityGenerator *cityGenerator = [[TSWCityGenerator alloc] init]; (void)cityGenerator;
    TSWMarchingCubes *marchingCubes = [[TSWMarchingCubes alloc] init]; (void)marchingCubes;
    TSWViewHelper *viewHelper = [[TSWViewHelper alloc] init]; (void)viewHelper;
    TSWUnwrapUVsOptions *unwrapOptions = [[TSWUnwrapUVsOptions alloc] init]; (void)unwrapOptions;
    TSWMeshletGeometryUtils *meshletUtils = [[TSWMeshletGeometryUtils alloc] init]; (void)meshletUtils;
    TSWJXLLoader *jxlLoader = [[TSWJXLLoader alloc] init]; (void)jxlLoader;
    TSWLineMaterial *lineMaterial = [[TSWLineMaterial alloc] init]; (void)lineMaterial;
    TSWLine2 *fatLine = [[TSWLine2 alloc] init]; (void)fatLine;
    TSWLDrawConditionalLineMaterial *ldrawLineMaterial = [[TSWLDrawConditionalLineMaterial alloc] init]; (void)ldrawLineMaterial;
    TSWCSMOptions *csmOptions = [[TSWCSMOptions alloc] init]; (void)csmOptions;
    TSWCSMHelper *csmHelper = [[TSWCSMHelper alloc] init]; (void)csmHelper;
    TSWNRRDLoader *nrrdLoader = [[TSWNRRDLoader alloc] init]; (void)nrrdLoader;
    TSWRectAreaLightTexturesLib *ltcLib = [TSWRectAreaLightTexturesLib create]; (void)ltcLib;
    TSWVTKLoader *vtkLoader = [[TSWVTKLoader alloc] init]; (void)vtkLoader;
    TSWSimplifyModifier *simplifyModifier = [[TSWSimplifyModifier alloc] init]; (void)simplifyModifier;
    TSWCSMShadowNodeOptions *csmNodeOptions = [[TSWCSMShadowNodeOptions alloc] init]; (void)csmNodeOptions;
    TSWSPZLoader *spzLoader = [[TSWSPZLoader alloc] init]; (void)spzLoader;
    TSWUltraHDRLoader *ultraHDRLoader = [[TSWUltraHDRLoader alloc] init]; (void)ultraHDRLoader;
    TSWVRMLLoader *vrmlLoader = [[TSWVRMLLoader alloc] init]; (void)vrmlLoader;
    TSWConvexGeometry *convexGeometry = [[TSWConvexGeometry alloc] init]; (void)convexGeometry;
    TSWInteractiveGroup *interactiveGroup = [[TSWInteractiveGroup alloc] init]; (void)interactiveGroup;
    [TSWRectAreaLightUniformsLib setup];
    (void)NSClassFromString(@"TSWSSAOPass");
    (void)NSClassFromString(@"TSWSAOPass");
    TSWMaterialXLog *materialXLog = [[TSWMaterialXLog alloc] init]; (void)materialXLog;
    (void)[TSWMaterialXUtils normalizeSpaceNameWithValue:@"world" fallback:@"world"];
    (void)NSClassFromString(@"TSWDynamicLighting");
    (void)NSClassFromString(@"TSWLightProbeGrid");
    (void)NSClassFromString(@"TSWLightProbeGridNode");
    (void)NSClassFromString(@"TSWSculptorMesh");
    (void)NSClassFromString(@"TSWFlow");
    (void)NSClassFromString(@"TSWSunLightNode");
    (void)NSClassFromString(@"TSWSunShadowNode");
    TSWConvexHull *convexHull = [[TSWConvexHull alloc] init]; (void)convexHull;
    TSWWebGLTextureUtils *webGLTextureUtils = [[TSWWebGLTextureUtils alloc] init]; (void)webGLTextureUtils;
    TSWWebGPUTextureUtils *webGPUTextureUtils = [[TSWWebGPUTextureUtils alloc] init]; (void)webGPUTextureUtils;
    TSWSkinnedMesh *skinnedMesh = [[TSWSkinnedMesh alloc] init];
    TSWCCDIKBoneLink *boneLink = [[TSWCCDIKBoneLink alloc] initWithIndex:0];
    TSWCCDIKIK *ik = [[TSWCCDIKIK alloc] initWithTarget:0 effector:0 links:@[boneLink]];
    TSWCCDIKSolver *ikSolver = [[TSWCCDIKSolver alloc] initWithMesh:skinnedMesh iks:@[ik]];
    [ikSolver update];
    (void)ikSolver;

    TSWVector3 *direction = [[TSWVector3 alloc] initWithX:1.0 y:1.0 z:1.0];
    [direction normalize];
    TSWDataTexture *texture = [[TSWDataTexture alloc] initWithWidth:2 height:2];
    [texture markNeedsUpdate];
    TSWColor *tint = [[TSWColor alloc] initWithHex:0x33ccff];
    [tint multiplyScalar:1.0];
    const char *uuid = [[TSWMathUtils generateUUID] UTF8String];
    (void)uuid;
    (void)direction;
    (void)texture;
    (void)tint;
    return scene;
}

static TSWPerspectiveCamera *BuildCamera(void) {
    TSWPerspectiveCamera *camera = [[TSWPerspectiveCamera alloc] initWithFov:42 aspect:(16.0 / 10.0) near:0.1 far:100];
    [camera setPositionX:0 y:1.35 z:5.2];
    [camera lookAtX:0 y:0.1 z:0];
    return camera;
}

@interface ObjCShowcaseDelegate : NSObject <NSApplicationDelegate>
@property (nonatomic, strong) NSWindow *window;
@property (nonatomic, strong) TSWMetalHost *host;
@property (nonatomic, strong) TSWMesh *mesh;
@end

@implementation ObjCShowcaseDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    TSWMesh *mesh = nil;
    TSWScene *scene = BuildScene(&mesh);
    TSWPerspectiveCamera *camera = BuildCamera();
    self.mesh = mesh;

    NSRect frame = NSMakeRect(0, 0, 960, 600);
    NSWindowStyleMask style = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable;
    NSWindow *window = [[NSWindow alloc] initWithContentRect:frame styleMask:style backing:NSBackingStoreBuffered defer:NO];
    window.title = @"ThreeSwift Objective-C Showcase";

    TSWMetalHost *host = [[TSWMetalHost alloc] initWithFrame:frame];
    if (host.errorDescription) {
        NSLog(@"%@", host.errorDescription);
        [NSApp terminate:nil];
        return;
    }
    window.contentView = (NSView *)host.metalView;
    [host setScene:scene];
    [host setCamera:camera];
    TSWControlsHost *controlsHost = [[TSWControlsHost alloc] initWithWidth:960 height:600];
    TSWOrbitControls *controls = [[TSWOrbitControls alloc] initWithObject:camera host:controlsHost];
    [controls setEnableDamping:YES];
    [controls update];
    [host.renderer setToneMappingExposure:1.0];
    (void)controls;
    TSWMesh *animatedMesh = mesh;
    host.onFrame = ^(double time) {
        [animatedMesh setRotationX:24.0 y:(float)(time * 28.0) z:0.0];
    };
    [host start];
    [window center];
    [window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
    self.window = window;
    self.host = host;
}

- (void)applicationWillTerminate:(NSNotification *)notification {
    [self.host dispose];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
    return YES;
}

@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        if (argc >= 3 && strcmp(argv[1], "--render") == 0) {
            TSWMesh *mesh = nil;
            TSWScene *scene = BuildScene(&mesh);
            TSWPerspectiveCamera *camera = BuildCamera();
            TSWOffscreenRenderer *renderer = [[TSWOffscreenRenderer alloc] initWithWidth:960 height:600];
            if (renderer.errorDescription) {
                fprintf(stderr, "%s\n", renderer.errorDescription.UTF8String);
                return 1;
            }
            TSWOBJExporter *exporter = [[TSWOBJExporter alloc] init];
            NSString *obj = [exporter parseObject:scene];
            printf("Exported OBJ bytes: %lu\n", (unsigned long)obj.length);
            NSString *path = [NSString stringWithUTF8String:argv[2]];
            if (![renderer renderPNGScene:scene camera:camera toPath:path]) {
                fprintf(stderr, "%s\n", renderer.errorDescription ? renderer.errorDescription.UTF8String : "render failed");
                return 1;
            }
            printf("Rendered %s\n", path.UTF8String);
            return 0;
        }
        NSApplication *app = [NSApplication sharedApplication];
        ObjCShowcaseDelegate *delegate = [[ObjCShowcaseDelegate alloc] init];
        app.delegate = delegate;
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];
        [app run];
    }
    return 0;
}
