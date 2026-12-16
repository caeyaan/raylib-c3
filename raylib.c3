// NOTE: Raylib C to C3 interface
// You can paste this in your project!
//
// Most functions can be found right here:
//          https://github.com/raysan5/raylib/blob/master/src/raylib.h#L988
//
// WARN: I had to comment out the SetTraceLogCallback() function for compatibility issues.
// The reason is that C3 doesn't have a `va_list` *platform-specifc* type, and I'm lazy.

module rl;


// NOTE: Types

// C3 uint == C unsigned int
// C3 char == C unsigned char
struct Vector2
{
    float x;
    float y;
}
struct Vector3
{
    float x;
    float y;
    float z;
}
struct Vector4
{
    float x;
    float y;
    float z;
    float w;
}
alias Quaternion = Vector4;
struct Matrix
{
    float m0, m4, m8, m12; // first row
    float m1, m5, m9, m13; // second row
    float m2, m6, m10, m14; // third row
    float m3, m7, m11, m15; // fourth row
}
struct Color
{
    char r;
    char g;
    char b;
    char a;
} // rgba
struct Rectangle
{
    float x; // Rectangle top-left corner position x
    float y; // Rectangle top-left corner position y
    float width; // Rectangle width
    float height; // Rectangle height
}
struct Image
{
    void* data; // Image raw data
    int width; // Image base width
    int height; // Image base height
    int mipmaps; // Mipmap levels, 1 by default
    int format; // Data format (PixelFormat type)
}
struct Texture
{
    uint id; // OpenGL texture id
    int width; // Texture base width
    int height; // Texture base height
    int mipmaps; // Mipmap levels, 1 by default
    int format; // Data format (PixelFormat type)
}
alias Texture2D = Texture;
alias TextureCubemap = Texture;

struct RenderTexture
{
    uint id; // OpenGL framebuffer object id
    Texture texture; // Color buffer attachment texture
    Texture depth; // Depth buffer attachment texture
}
alias RenderTexture2D = RenderTexture;

struct NPatchInfo
{
    Rectangle source; // Texture source rectangle
    int left; // Left border offset
    int top; // Top border offset
    int right; // Right border offset
    int bottom; // Bottom border offset
    int layout; // Layout of the n-patch: 3x3, 1x3 or 3x1
}
struct GlyphInfo
{
    int value; // Character value (Unicode)
    int offsetX; // Character offset X when drawing
    int offsetY; // Character offset Y when drawing
    int advanceX; // Character advance position X
    Image image; // Character image data
}

struct Font
{
    int baseSize; // Base size (default chars height)
    int glyphCount; // Number of glyph characters
    int glyphPadding; // Padding around the glyph characters
    Texture2D texture; // Texture atlas containing the glyphs
    Rectangle* recs; // Rectangles in texture for the glyphs
    GlyphInfo* glyphs; // Glyphs info data
}

struct Camera3D
{
    Vector3 position; // Camera position
    Vector3 target; // Camera target it looks-at
    Vector3 up; // Camera up vector (rotation over its axis)
    float fovy; // Camera field-of-view aperture in Y (degrees) in perspective, used as near plane height in world units in orthographic
    int projection; // Camera projection: CAMERA_PERSPECTIVE or CAMERA_ORTHOGRAPHIC
} // https://github.com/raysan5/raylib/blob/master/src/raylib.h#L401C1-L402C34
alias Camera = Camera3D;
struct Camera2D
{
    Vector2 offset; // Camera offset (screen space offset from window origin, unscaled by DPI, real pixel size)
    Vector2 target; // Camera target (world space target point that is mapped to screen space offset)
    float rotation; // Camera rotation in degrees (pivots around target)
    float zoom; // Camera zoom (scaling around target), must not be set to 0, set to 1.0f for no scale
}
struct Mesh
{
    int vertexCount; // Number of vertices stored in arrays
    int triangleCount; // Number of triangles stored (indexed or not)

    // Vertex attributes data
    float* vertices; // Vertex position (XYZ - 3 components per vertex) (shader-location = 0)
    float* texcoords; // Vertex texture coordinates (UV - 2 components per vertex) (shader-location = 1)
    float* texcoords2; // Vertex texture second coordinates (UV - 2 components per vertex) (shader-location = 5)
    float* normals; // Vertex normals (XYZ - 3 components per vertex) (shader-location = 2)
    float* tangents; // Vertex tangents (XYZW - 4 components per vertex) (shader-location = 4)
    char* colors; // Vertex colors (RGBA - 4 components per vertex) (shader-location = 3)
    ushort* indices; // Vertex indices (in case vertex data comes indexed)

    // Skin data for animation
    int boneCount; // Number of bones (MAX: 256 bones)
    char* boneIndices; // Vertex bone indices, up to 4 bones influence by vertex (skinning) (shader-location = 6)
    float* boneWeights; // Vertex bone weight, up to 4 bones influence by vertex (skinning) (shader-location = 7)

    // Runtime animation vertex data (CPU skinning)
    // NOTE: In case of GPU skinning, not used, pointers are NULL
    float* animVertices; // Animated vertex positions (after bones transformations)
    float* animNormals; // Animated normals (after bones transformations)

    // OpenGL identifiers
    uint vaoId; // OpenGL Vertex Array Object id
    uint* vboId; // OpenGL Vertex Buffer Objects id (default vertex data)
}
struct Shader
{
    uint id; // Shader program id
    int* locs; // Shader locations array (RL_MAX_SHADER_LOCATIONS)
}
struct MaterialMap
{
    Texture2D texture; // Material map texture
    Color color; // Material map color
    float value; // Material map value
}
struct Material
{
    Shader shader; // Material shader
    MaterialMap* maps; // Material maps array (MAX_MATERIAL_MAPS)
    float[4] params; // Material generic parameters (if required)
}
struct Transform
{
    Vector3 translation; // Translation
    Quaternion rotation; // Rotation
    Vector3 scale; // Scale
}
alias ModelAnimPose = Transform*;

struct BoneInfo
{
    char[32] name; // Bone name
    int parent; // Bone parent
}
struct ModelSkeleton
{
    uint boneCount; // Number of bones
    BoneInfo* bones; // Bones information (skeleton)
    ModelAnimPose bindPose; // Bones base transformation (Transform[])
}
struct Model
{
    Matrix transform; // Local transform matrix

    int meshCount; // Number of meshes
    int materialCount; // Number of materials
    Mesh* meshes; // Meshes array
    Material* materials; // Materials array
    int* meshMaterial; // Mesh material number

    // Animation data
    ModelSkeleton skeleton; // Skeleton for animation

    // Runtime animation data (CPU/GPU skinning)
    ModelAnimPose currentPose; // Current animation pose (Transform[])
    Matrix* boneMatrices; // Bones animated transformation matrices
}
struct ModelAnimation
{
    char[32] name; // Animation name
    uint boneCount; // Number of bones (per pose)
    int keyframeCount; // Number of animation key frames
    ModelAnimPose* keyframePoses; // Animation sequence keyframe poses [keyframe][pose]
}

// Ray, ray for raycasting
struct Ray
{
    Vector3 position; // Ray position (origin)
    Vector3 direction; // Ray direction (normalized)
}

// RayCollision, ray hit information
struct RayCollision
{
    bool hit; // Did the ray hit something?
    float distance; // Distance to the nearest hit
    Vector3 point; // Point of the nearest hit
    Vector3 normal; // Surface normal of hit
}

struct BoundingBox
{
    Vector3 min; // Minimum vertex box-corner
    Vector3 max; // Maximum vertex box-corner
}

// Wave, audio wave data
struct Wave
{
    uint frameCount; // Total number of frames (considering channels)
    uint sampleRate; // Frequency (samples per second)
    uint sampleSize; // Bit depth (bits per sample): 8, 16, 32 (24 not supported)
    uint channels; // Number of channels (1-mono, 2-stereo, ...)
    void* data; // Buffer data pointer
}

struct AudioStream
{
    void** buffer; // Pointer to internal data used by the audio system
    void** processor; // Pointer to internal data processor, useful for audio effects
    uint sampleRate; // Frequency (samples per second)
    uint sampleSize; // Bit depth (bits per sample): 8, 16, 32 (24 not supported)
    uint channels; // Number of channels (1-mono, 2-stereo, ...)
}
struct Sound
{
    AudioStream stream;
    uint frameCount;
}
struct Music
{
    AudioStream stream; // Audio stream
    uint frameCount; // Total number of frames (considering channels)
    bool looping; // Music looping enable

    int ctxType; // Type of music context (audio filetype)
    void* ctxData; // Audio context data, depends on type
}
struct VrDeviceInfo
{
    int hResolution; // Horizontal resolution in pixels
    int vResolution; // Vertical resolution in pixels
    float hScreenSize; // Horizontal size in meters
    float vScreenSize; // Vertical size in meters
    float eyeToScreenDistance; // Distance between eye and display in meters
    float lensSeparationDistance; // Lens separation distance in meters
    float interpupillaryDistance; // IPD (distance between pupils) in meters
    float[4] lensDistortionValues; // Lens distortion constant parameters
    float[4] chromaAbCorrection; // Chromatic aberration correction parameters
}
struct VrStereoConfig
{
    Matrix[2] projection; // VR projection matrices (per eye)
    Matrix[2] viewOffset; // VR view offset matrices (per eye)
    float[2] leftLensCenter; // VR left lens center
    float[2] rightLensCenter; // VR right lens center
    float[2] leftScreenCenter; // VR left screen center
    float[2] rightScreenCenter; // VR right screen center
    float[2] scale; // VR distortion scale
    float[2] scaleIn; // VR distortion scale in
}

struct FilePathList
{
    uint count; // Filepaths entries count
    char** paths; // Filepaths entries
}
// Automation event
struct AutomationEvent
{
    uint frame; // Event frame
    uint type; // Event type (AutomationEventType)
    int[4] params; // Event parameters (if required)
}
// Automation event list
struct AutomationEventList
{
    uint capacity; // Events max entries (MAX_AUTOMATION_EVENTS)
    uint count; // Events entries count
    AutomationEvent* events; // Events entries
}

// NOTE: (Function pointer aliases)

//alias TraceLogCallback = fn void(int logLevel, char* text, va_list args);

alias LoadFileDataCallback = fn char* (char* fileName, uint* dataSize);
alias SaveFileDataCallback = fn void(char* fileName, void* data, uint dataSize);
alias LoadFileTextCallback = fn char* (char* fileName);
alias SaveFileTextCallback = fn void(char* fileName, char* text);

alias AudioCallback = fn void(void* bufferData, uint frames);

// NOTE: Functions

//////////////////////////////////////////////////////////////////////////////////////////
///

extern fn void initWindow(int width, int height, char* title) @cname("InitWindow");
extern fn void closeWindow() @cname("CloseWindow");
extern fn bool windowShouldClose() @cname("WindowShouldClose");
extern fn bool isWindowReady() @cname("IsWindowReady");
extern fn bool isWindowFullscreen() @cname("IsWindowFullscreen");
extern fn bool isWindowHidden() @cname("IsWindowHidden");
extern fn bool isWindowMinimized() @cname("IsWindowMinimized");
extern fn bool isWindowMaximized() @cname("IsWindowMaximized");
extern fn bool isWindowFocused() @cname("IsWindowFocused");
extern fn bool isWindowResized() @cname("IsWindowResized");
extern fn bool isWindowState(uint flag) @cname("IsWindowState");
extern fn void setWindowState(uint flags) @cname("SetWindowState");
extern fn void clearWindowState(uint flags) @cname("ClearWindowState");
extern fn void toggleFullscreen() @cname("ToggleFullscreen");
extern fn void toggleBorderlessWindowed() @cname("ToggleBorderlessWindowed");
extern fn void maximizeWindow() @cname("MaximizeWindow");
extern fn void minimizeWindow() @cname("MinimizeWindow");
extern fn void restoreWindow() @cname("RestoreWindow");
extern fn void setWindowIcon(Image image) @cname("SetWindowIcon");
extern fn void setWindowIcons(Image* images, int count) @cname("SetWindowIcons");
extern fn void setWindowTitle(char* title) @cname("SetWindowTitle");
extern fn void setWindowPosition(int x, int y) @cname("SetWindowPosition");
extern fn void setWindowMonitor(int monitor) @cname("SetWindowMonitor");
extern fn void setWindowMinSize(int width, int height) @cname("SetWindowMinSize");
extern fn void setWindowMaxSize(int width, int height) @cname("SetWindowMaxSize");
extern fn void setWindowSize(int width, int height) @cname("SetWindowSize");
extern fn void setWindowOpacity(float opacity) @cname("SetWindowOpacity");
extern fn void setWindowFocused() @cname("SetWindowFocused");
extern fn int getScreenWidth() @cname("GetScreenWidth");
extern fn int getScreenHeight() @cname("GetScreenHeight");
extern fn int getRenderWidth() @cname("GetRenderWidth");
extern fn int getRenderHeight() @cname("GetRenderHeight");
extern fn int getMonitorCount() @cname("GetMonitorCount");
extern fn int getCurrentMonitor() @cname("GetCurrentMonitor");
extern fn Vector2 getMonitorPosition(int monitor) @cname("GetMonitorPosition");
extern fn int getMonitorWidth(int monitor) @cname("GetMonitorWidth");
extern fn int getMonitorHeight(int monitor) @cname("GetMonitorHeight");
extern fn int getMonitorPhysicalWidth(int monitor) @cname("GetMonitorPhysicalWidth");
extern fn int getMonitorPhysicalHeight(int monitor) @cname("GetMonitorPhysicalHeight");
extern fn int getMonitorRefreshRate(int monitor) @cname("GetMonitorRefreshRate");
extern fn Vector2 getWindowPosition() @cname("GetWindowPosition");
extern fn Vector2 getWindowScaleDPI() @cname("GetWindowScaleDPI");
extern fn void setClipboardText(char* text) @cname("SetClipboardText");
extern fn bool setClipboardImage(Image image) @cname("SetClipboardImage");
extern fn Image getClipboardImage() @cname("GetClipboardImage");
extern fn void enableEventWaiting() @cname("EnableEventWaiting");
extern fn void disableEventWaiting() @cname("DisableEventWaiting");
extern fn void showCursor() @cname("ShowCursor");
extern fn void hideCursor() @cname("HideCursor");
extern fn bool isCursorHidden() @cname("IsCursorHidden");
extern fn void enableCursor() @cname("EnableCursor");
extern fn void disableCursor() @cname("DisableCursor");
extern fn bool isCursorOnScreen() @cname("IsCursorOnScreen");
extern fn void clearBackground(Color color) @cname("ClearBackground");
extern fn void beginDrawing() @cname("BeginDrawing");
extern fn void endDrawing() @cname("EndDrawing");
extern fn void beginMode2D(Camera2D camera) @cname("BeginMode2D");
extern fn void endMode2D() @cname("EndMode2D");
extern fn void beginMode3D(Camera3D camera) @cname("BeginMode3D");
extern fn void endMode3D() @cname("EndMode3D");
extern fn void beginTextureMode(RenderTexture2D target) @cname("BeginTextureMode");
extern fn void endTextureMode() @cname("EndTextureMode");
extern fn void beginShaderMode(Shader shader) @cname("BeginShaderMode");
extern fn void endShaderMode() @cname("EndShaderMode");
extern fn void beginBlendMode(int mode) @cname("BeginBlendMode");
extern fn void endBlendMode() @cname("EndBlendMode");
extern fn void beginScissorMode(int x, int y, int width, int height) @cname("BeginScissorMode");
extern fn void endScissorMode() @cname("EndScissorMode");
extern fn void beginVrStereoMode(VrStereoConfig config) @cname("BeginVrStereoMode");
extern fn void endVrStereoMode() @cname("EndVrStereoMode");
extern fn VrStereoConfig loadVrStereoConfig(VrDeviceInfo device) @cname("LoadVrStereoConfig");
extern fn void unloadVrStereoConfig(VrStereoConfig config) @cname("UnloadVrStereoConfig");
extern fn Shader loadShader(char* vsFileName, char* fsFileName) @cname("LoadShader");
extern fn Shader loadShaderFromMemory(char* vsCode, char* fsCode) @cname("LoadShaderFromMemory");
extern fn bool isShaderValid(Shader shader) @cname("IsShaderValid");
extern fn int getShaderLocation(Shader shader, char* uniformName) @cname("GetShaderLocation");
extern fn int getShaderLocationAttrib(Shader shader, char* attribName) @cname("GetShaderLocationAttrib");
extern fn void setShaderValue(Shader shader, int locIndex, void* value, int uniformType) @cname("SetShaderValue");
extern fn void setShaderValueV(Shader shader, int locIndex, void* value, int uniformType, int count) @cname("SetShaderValueV");
extern fn void setShaderValueMatrix(Shader shader, int locIndex, Matrix mat) @cname("SetShaderValueMatrix");
extern fn void setShaderValueTexture(Shader shader, int locIndex, Texture2D texture) @cname("SetShaderValueTexture");
extern fn void unloadShader(Shader shader) @cname("UnloadShader");
extern fn Ray getScreenToWorldRay(Vector2 position, Camera camera) @cname("GetScreenToWorldRay");
extern fn Ray getScreenToWorldRayEx(Vector2 position, Camera camera, int width, int height) @cname("GetScreenToWorldRayEx");
extern fn Vector2 getWorldToScreen(Vector3 position, Camera camera) @cname("GetWorldToScreen");
extern fn Vector2 getWorldToScreenEx(Vector3 position, Camera camera, int width, int height) @cname("GetWorldToScreenEx");
extern fn Vector2 getWorldToScreen2D(Vector2 position, Camera2D camera) @cname("GetWorldToScreen2D");
extern fn Vector2 getScreenToWorld2D(Vector2 position, Camera2D camera) @cname("GetScreenToWorld2D");
extern fn Matrix getCameraMatrix(Camera camera) @cname("GetCameraMatrix");
extern fn Matrix getCameraMatrix2D(Camera2D camera) @cname("GetCameraMatrix2D");
extern fn void setTargetFPS(int fps) @cname("SetTargetFPS");
extern fn float getFrameTime() @cname("GetFrameTime");
extern fn double getTime() @cname("GetTime");
extern fn int getFPS() @cname("GetFPS");
extern fn void swapScreenBuffer() @cname("SwapScreenBuffer");
extern fn void pollInputEvents() @cname("PollInputEvents");
extern fn void waitTime(double seconds) @cname("WaitTime");
extern fn void setRandomSeed(uint seed) @cname("SetRandomSeed");
extern fn int getRandomValue(int min, int max) @cname("GetRandomValue");
extern fn void unloadRandomSequence(int* sequence) @cname("UnloadRandomSequence");
extern fn void takeScreenshot(char* fileName) @cname("TakeScreenshot");
extern fn void setConfigFlags(uint flags) @cname("SetConfigFlags");
extern fn void openURL(char* url) @cname("OpenURL");
extern fn void setTraceLogLevel(int logLevel) @cname("SetTraceLogLevel");
extern fn void traceLog(int logLevel, char* text, ...) @cname("TraceLog");
//extern fn void setTraceLogCallback(TraceLogCallback callback) @cname("SetTraceLogCallback");
extern fn void memFree(void* ptr) @cname("MemFree");
extern fn void unloadFileData(char* data) @cname("UnloadFileData");
extern fn bool saveFileData(char* fileName, void* data, int dataSize) @cname("SaveFileData");
extern fn bool exportDataAsCode(char* data, int dataSize, char* fileName) @cname("ExportDataAsCode");
extern fn void unloadFileText(char* text) @cname("UnloadFileText");
extern fn bool saveFileText(char* fileName, char* text) @cname("SaveFileText");
extern fn void setLoadFileDataCallback(LoadFileDataCallback callback) @cname("SetLoadFileDataCallback");
extern fn void setSaveFileDataCallback(SaveFileDataCallback callback) @cname("SetSaveFileDataCallback");
extern fn void setLoadFileTextCallback(LoadFileTextCallback callback) @cname("SetLoadFileTextCallback");
extern fn void setSaveFileTextCallback(SaveFileTextCallback callback) @cname("SetSaveFileTextCallback");
extern fn int fileRename(char* fileName, char* fileRename) @cname("FileRename");
extern fn int fileRemove(char* fileName) @cname("FileRemove");
extern fn int fileCopy(char* srcPath, char* dstPath) @cname("FileCopy");
extern fn int fileMove(char* srcPath, char* dstPath) @cname("FileMove");
extern fn int fileTextReplace(char* fileName, char* search, char* replacement) @cname("FileTextReplace");
extern fn int fileTextFindIndex(char* fileName, char* search) @cname("FileTextFindIndex");
extern fn bool fileExists(char* fileName) @cname("FileExists");
extern fn bool directoryExists(char* dirPath) @cname("DirectoryExists");
extern fn bool isFileExtension(char* fileName, char* ext) @cname("IsFileExtension");
extern fn bool isFileHidden(char* filePath) @cname("IsFileHidden");
extern fn int getFileLength(char* fileName) @cname("GetFileLength");
extern fn long getFileModTime(char* fileName) @cname("GetFileModTime");
extern fn int makeDirectory(char* dirPath) @cname("MakeDirectory");
extern fn int changeDirectory(char* dirPath) @cname("ChangeDirectory");
extern fn bool isPathFile(char* path) @cname("IsPathFile");
extern fn bool isPathDirectory(char* path) @cname("IsPathDirectory");
extern fn bool isPathAbsolute(char* path) @cname("IsPathAbsolute");
extern fn bool isFileNameValid(char* fileName) @cname("IsFileNameValid");
extern fn FilePathList loadDirectoryFiles(char* dirPath) @cname("LoadDirectoryFiles");
extern fn FilePathList loadDirectoryFilesEx(char* basePath, char* filter, bool scanSubdirs) @cname("LoadDirectoryFilesEx");
extern fn void unloadDirectoryFiles(FilePathList files) @cname("UnloadDirectoryFiles");
extern fn bool isFileDropped() @cname("IsFileDropped");
extern fn FilePathList loadDroppedFiles() @cname("LoadDroppedFiles");
extern fn void unloadDroppedFiles(FilePathList files) @cname("UnloadDroppedFiles");
extern fn uint getDirectoryFileCount(char* dirPath) @cname("GetDirectoryFileCount");
extern fn uint getDirectoryFileCountEx(char* basePath, char* filter, bool scanSubdirs) @cname("GetDirectoryFileCountEx");
extern fn uint computeCRC32(char* data, int dataSize) @cname("ComputeCRC32");
extern fn AutomationEventList loadAutomationEventList(char* fileName) @cname("LoadAutomationEventList");
extern fn void unloadAutomationEventList(AutomationEventList list) @cname("UnloadAutomationEventList");
extern fn bool exportAutomationEventList(AutomationEventList list, char* fileName) @cname("ExportAutomationEventList");
extern fn void setAutomationEventList(AutomationEventList* list) @cname("SetAutomationEventList");
extern fn void setAutomationEventBaseFrame(int frame) @cname("SetAutomationEventBaseFrame");
extern fn void startAutomationEventRecording() @cname("StartAutomationEventRecording");
extern fn void stopAutomationEventRecording() @cname("StopAutomationEventRecording");
extern fn void playAutomationEvent(AutomationEvent event) @cname("PlayAutomationEvent");
extern fn bool isKeyPressed(int key) @cname("IsKeyPressed");
extern fn bool isKeyPressedRepeat(int key) @cname("IsKeyPressedRepeat");
extern fn bool isKeyDown(int key) @cname("IsKeyDown");
extern fn bool isKeyReleased(int key) @cname("IsKeyReleased");
extern fn bool isKeyUp(int key) @cname("IsKeyUp");
extern fn int getKeyPressed() @cname("GetKeyPressed");
extern fn int getCharPressed() @cname("GetCharPressed");
extern fn void setExitKey(int key) @cname("SetExitKey");
extern fn bool isGamepadAvailable(int gamepad) @cname("IsGamepadAvailable");
extern fn bool isGamepadButtonPressed(int gamepad, int button) @cname("IsGamepadButtonPressed");
extern fn bool isGamepadButtonDown(int gamepad, int button) @cname("IsGamepadButtonDown");
extern fn bool isGamepadButtonReleased(int gamepad, int button) @cname("IsGamepadButtonReleased");
extern fn bool isGamepadButtonUp(int gamepad, int button) @cname("IsGamepadButtonUp");
extern fn int getGamepadButtonPressed() @cname("GetGamepadButtonPressed");
extern fn int getGamepadAxisCount(int gamepad) @cname("GetGamepadAxisCount");
extern fn float getGamepadAxisMovement(int gamepad, int axis) @cname("GetGamepadAxisMovement");
extern fn int setGamepadMappings(char* mappings) @cname("SetGamepadMappings");
extern fn void setGamepadVibration(int gamepad, float leftMotor, float rightMotor, float duration) @cname("SetGamepadVibration");
extern fn bool isMouseButtonPressed(int button) @cname("IsMouseButtonPressed");
extern fn bool isMouseButtonDown(int button) @cname("IsMouseButtonDown");
extern fn bool isMouseButtonReleased(int button) @cname("IsMouseButtonReleased");
extern fn bool isMouseButtonUp(int button) @cname("IsMouseButtonUp");
extern fn int getMouseX() @cname("GetMouseX");
extern fn int getMouseY() @cname("GetMouseY");
extern fn Vector2 getMousePosition() @cname("GetMousePosition");
extern fn Vector2 getMouseDelta() @cname("GetMouseDelta");
extern fn void setMousePosition(int x, int y) @cname("SetMousePosition");
extern fn void setMouseOffset(int offsetX, int offsetY) @cname("SetMouseOffset");
extern fn void setMouseScale(float scaleX, float scaleY) @cname("SetMouseScale");
extern fn float getMouseWheelMove() @cname("GetMouseWheelMove");
extern fn Vector2 getMouseWheelMoveV() @cname("GetMouseWheelMoveV");
extern fn void setMouseCursor(int cursor) @cname("SetMouseCursor");
extern fn int getTouchX() @cname("GetTouchX");
extern fn int getTouchY() @cname("GetTouchY");
extern fn Vector2 getTouchPosition(int index) @cname("GetTouchPosition");
extern fn int getTouchPointId(int index) @cname("GetTouchPointId");
extern fn int getTouchPointCount() @cname("GetTouchPointCount");
extern fn void setGesturesEnabled(uint flags) @cname("SetGesturesEnabled");
extern fn bool isGestureDetected(uint gesture) @cname("IsGestureDetected");
extern fn int getGestureDetected() @cname("GetGestureDetected");
extern fn float getGestureHoldDuration() @cname("GetGestureHoldDuration");
extern fn Vector2 getGestureDragVector() @cname("GetGestureDragVector");
extern fn float getGestureDragAngle() @cname("GetGestureDragAngle");
extern fn Vector2 getGesturePinchVector() @cname("GetGesturePinchVector");
extern fn float getGesturePinchAngle() @cname("GetGesturePinchAngle");
extern fn void updateCamera(Camera* camera, int mode) @cname("UpdateCamera");
extern fn void updateCameraPro(Camera* camera, Vector3 movement, Vector3 rotation, float zoom) @cname("UpdateCameraPro");
extern fn void setShapesTexture(Texture2D texture, Rectangle rec) @cname("SetShapesTexture");
extern fn Texture2D getShapesTexture() @cname("GetShapesTexture");
extern fn Rectangle getShapesTextureRectangle() @cname("GetShapesTextureRectangle");
extern fn void drawPixel(int posX, int posY, Color color) @cname("DrawPixel");
extern fn void drawPixelV(Vector2 position, Color color) @cname("DrawPixelV");
extern fn void drawLine(int startPosX, int startPosY, int endPosX, int endPosY, Color color) @cname("DrawLine");
extern fn void drawLineV(Vector2 startPos, Vector2 endPos, Color color) @cname("DrawLineV");
extern fn void drawLineEx(Vector2 startPos, Vector2 endPos, float thick, Color color) @cname("DrawLineEx");
extern fn void drawLineStrip(Vector2* points, int pointCount, Color color) @cname("DrawLineStrip");
extern fn void drawLineBezier(Vector2 startPos, Vector2 endPos, float thick, Color color) @cname("DrawLineBezier");
extern fn void drawLineDashed(Vector2 startPos, Vector2 endPos, int dashSize, int spaceSize, Color color) @cname("DrawLineDashed");
extern fn void drawTriangle(Vector2 v1, Vector2 v2, Vector2 v3, Color color) @cname("DrawTriangle");
extern fn void drawTriangleGradient(Vector2 v1, Vector2 v2, Vector2 v3, Color c1, Color c2, Color c3) @cname("DrawTriangleGradient");
extern fn void drawTriangleLines(Vector2 v1, Vector2 v2, Vector2 v3, Color color) @cname("DrawTriangleLines");
extern fn void drawTriangleLinesEx(Vector2 v1, Vector2 v2, Vector2 v3, float thick, Color color) @cname("DrawTriangleLinesEx");
extern fn void drawTriangleFan(Vector2* points, int pointCount, Color color) @cname("DrawTriangleFan");
extern fn void drawTriangleStrip(Vector2* points, int pointCount, Color color) @cname("DrawTriangleStrip");
extern fn void drawRectangle(int posX, int posY, int width, int height, Color color) @cname("DrawRectangle");
extern fn void drawRectangleV(Vector2 position, Vector2 size, Color color) @cname("DrawRectangleV");
extern fn void drawRectangleRec(Rectangle rec, Color color) @cname("DrawRectangleRec");
extern fn void drawRectanglePro(Rectangle rec, Vector2 origin, float rotation, Color color) @cname("DrawRectanglePro");
extern fn void drawRectangleGradientV(int posX, int posY, int width, int height, Color top, Color bottom) @cname("DrawRectangleGradientV");
extern fn void drawRectangleGradientH(int posX, int posY, int width, int height, Color left, Color right) @cname("DrawRectangleGradientH");
extern fn void drawRectangleGradientEx(Rectangle rec, Color col1, Color col2, Color col3, Color col4) @cname("DrawRectangleGradientEx");
extern fn void drawRectangleLines(int posX, int posY, int width, int height, Color color) @cname("DrawRectangleLines");
extern fn void drawRectangleLinesEx(Rectangle rec, float thick, Color color) @cname("DrawRectangleLinesEx");
extern fn void drawRectangleRounded(Rectangle rec, float roundness, int segments, Color color) @cname("DrawRectangleRounded");
extern fn void drawRectangleRoundedLines(Rectangle rec, float roundness, int segments, Color color) @cname("DrawRectangleRoundedLines");
extern fn void drawRectangleRoundedLinesEx(
    Rectangle rec,
    float roundness,
    int segments,
    float thick,
    Color color
) @cname("DrawRectangleRoundedLinesEx");
extern fn void drawPoly(Vector2 center, int sides, float radius, float rotation, Color color) @cname("DrawPoly");
extern fn void drawPolyLines(Vector2 center, int sides, float radius, float rotation, Color color) @cname("DrawPolyLines");
extern fn void drawPolyLinesEx(Vector2 center, int sides, float radius, float rotation, float thick, Color color) @cname("DrawPolyLinesEx");
extern fn void drawCircle(int centerX, int centerY, float radius, Color color) @cname("DrawCircle");
extern fn void drawCircleV(Vector2 center, float radius, Color color) @cname("DrawCircleV");
extern fn void drawCircleGradient(Vector2 center, float radius, Color inner, Color outer) @cname("DrawCircleGradient");
extern fn void drawCircleSector(Vector2 center, float radius, float startAngle, float endAngle, int segments, Color color) @cname("DrawCircleSector");
extern fn void drawCircleSectorLines(
    Vector2 center,
    float radius,
    float startAngle,
    float endAngle,
    int segments,
    Color color
) @cname("DrawCircleSectorLines");
extern fn void drawCircleSectorLinesEx(
    Vector2 center,
    float radius,
    float startAngle,
    float endAngle,
    int segments,
    float thick,
    Color color
) @cname("DrawCircleSectorLinesEx");
extern fn void drawCircleLines(int centerX, int centerY, float radius, Color color) @cname("DrawCircleLines");
extern fn void drawCircleLinesV(Vector2 center, float radius, Color color) @cname("DrawCircleLinesV");
extern fn void drawCircleLinesEx(Vector2 center, float radius, float thick, Color color) @cname("DrawCircleLinesEx");
extern fn void drawEllipse(int centerX, int centerY, float radiusH, float radiusV, Color color) @cname("DrawEllipse");
extern fn void drawEllipseV(Vector2 center, float radiusH, float radiusV, Color color) @cname("DrawEllipseV");
extern fn void drawEllipseLines(int centerX, int centerY, float radiusH, float radiusV, Color color) @cname("DrawEllipseLines");
extern fn void drawEllipseLinesV(Vector2 center, float radiusH, float radiusV, Color color) @cname("DrawEllipseLinesV");
extern fn void drawEllipseLinesEx(Vector2 center, float radiusH, float radiusV, float thick, Color color) @cname("DrawEllipseLinesEx");
extern fn void drawRing(
    Vector2 center,
    float innerRadius,
    float outerRadius,
    float startAngle,
    float endAngle,
    int segments,
    Color color
) @cname("DrawRing");
extern fn void drawRingLines(
    Vector2 center,
    float innerRadius,
    float outerRadius,
    float startAngle,
    float endAngle,
    int segments,
    Color color
) @cname("DrawRingLines");
extern fn void drawRingLinesEx(
    Vector2 center,
    float innerRadius,
    float outerRadius,
    float startAngle,
    float endAngle,
    int segments,
    float thick,
    Color color
) @cname("DrawRingLinesEx");
extern fn void drawSplineLinear(Vector2* points, int pointCount, float thick, Color color) @cname("DrawSplineLinear");
extern fn void drawSplineBasis(Vector2* points, int pointCount, float thick, Color color) @cname("DrawSplineBasis");
extern fn void drawSplineCatmullRom(Vector2* points, int pointCount, float thick, Color color) @cname("DrawSplineCatmullRom");
extern fn void drawSplineBezierQuadratic(Vector2* points, int pointCount, float thick, Color color) @cname("DrawSplineBezierQuadratic");
extern fn void drawSplineBezierCubic(Vector2* points, int pointCount, float thick, Color color) @cname("DrawSplineBezierCubic");
extern fn void drawSplineSegmentLinear(Vector2 p1, Vector2 p2, float thick, Color color) @cname("DrawSplineSegmentLinear");
extern fn void drawSplineSegmentBasis(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float thick, Color color) @cname("DrawSplineSegmentBasis");
extern fn void drawSplineSegmentCatmullRom(
    Vector2 p1,
    Vector2 p2,
    Vector2 p3,
    Vector2 p4,
    float thick,
    Color color
) @cname("DrawSplineSegmentCatmullRom");
extern fn void drawSplineSegmentBezierQuadratic(
    Vector2 p1,
    Vector2 c2,
    Vector2 p3,
    float thick,
    Color color
) @cname("DrawSplineSegmentBezierQuadratic");
extern fn void drawSplineSegmentBezierCubic(
    Vector2 p1,
    Vector2 c2,
    Vector2 c3,
    Vector2 p4,
    float thick,
    Color color
) @cname("DrawSplineSegmentBezierCubic");
extern fn Vector2 getSplinePointLinear(Vector2 startPos, Vector2 endPos, float t) @cname("GetSplinePointLinear");
extern fn Vector2 getSplinePointBasis(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float t) @cname("GetSplinePointBasis");
extern fn Vector2 getSplinePointCatmullRom(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float t) @cname("GetSplinePointCatmullRom");
extern fn Vector2 getSplinePointBezierQuadratic(Vector2 p1, Vector2 c2, Vector2 p3, float t) @cname("GetSplinePointBezierQuadratic");
extern fn Vector2 getSplinePointBezierCubic(Vector2 p1, Vector2 c2, Vector2 c3, Vector2 p4, float t) @cname("GetSplinePointBezierCubic");
extern fn bool checkCollisionRecs(Rectangle rec1, Rectangle rec2) @cname("CheckCollisionRecs");
extern fn bool checkCollisionCircles(Vector2 center1, float radius1, Vector2 center2, float radius2) @cname("CheckCollisionCircles");
extern fn bool checkCollisionCircleRec(Vector2 center, float radius, Rectangle rec) @cname("CheckCollisionCircleRec");
extern fn bool checkCollisionCircleLine(Vector2 center, float radius, Vector2 p1, Vector2 p2) @cname("CheckCollisionCircleLine");
extern fn bool checkCollisionPointRec(Vector2 point, Rectangle rec) @cname("CheckCollisionPointRec");
extern fn bool checkCollisionPointCircle(Vector2 point, Vector2 center, float radius) @cname("CheckCollisionPointCircle");
extern fn bool checkCollisionPointTriangle(Vector2 point, Vector2 p1, Vector2 p2, Vector2 p3) @cname("CheckCollisionPointTriangle");
extern fn bool checkCollisionPointLine(Vector2 point, Vector2 p1, Vector2 p2, int threshold) @cname("CheckCollisionPointLine");
extern fn bool checkCollisionPointPoly(Vector2 point, Vector2* points, int pointCount) @cname("CheckCollisionPointPoly");
extern fn bool checkCollisionLines(
    Vector2 startPos1,
    Vector2 endPos1,
    Vector2 startPos2,
    Vector2 endPos2,
    Vector2* collisionPoint
) @cname("CheckCollisionLines");
extern fn Rectangle getCollisionRec(Rectangle rec1, Rectangle rec2) @cname("GetCollisionRec");
extern fn Image loadImage(char* fileName) @cname("LoadImage");
extern fn Image loadImageRaw(char* fileName, int width, int height, int format, int headerSize) @cname("LoadImageRaw");
extern fn Image loadImageAnim(char* fileName, int* frames) @cname("LoadImageAnim");
extern fn Image loadImageAnimFromMemory(char* fileType, char* fileData, int dataSize, int* frames) @cname("LoadImageAnimFromMemory");
extern fn Image loadImageFromMemory(char* fileType, char* fileData, int dataSize) @cname("LoadImageFromMemory");
extern fn Image loadImageFromTexture(Texture2D texture) @cname("LoadImageFromTexture");
extern fn Image loadImageFromScreen() @cname("LoadImageFromScreen");
extern fn bool isImageValid(Image image) @cname("IsImageValid");
extern fn void unloadImage(Image image) @cname("UnloadImage");
extern fn bool exportImage(Image image, char* fileName) @cname("ExportImage");
extern fn bool exportImageAsCode(Image image, char* fileName) @cname("ExportImageAsCode");
extern fn Image genImageColor(int width, int height, Color color) @cname("GenImageColor");
extern fn Image genImageGradientLinear(int width, int height, int direction, Color start, Color end) @cname("GenImageGradientLinear");
extern fn Image genImageGradientRadial(int width, int height, float density, Color inner, Color outer) @cname("GenImageGradientRadial");
extern fn Image genImageGradientSquare(int width, int height, float density, Color inner, Color outer) @cname("GenImageGradientSquare");
extern fn Image genImageChecked(int width, int height, int checksX, int checksY, Color col1, Color col2) @cname("GenImageChecked");
extern fn Image genImageWhiteNoise(int width, int height, float factor) @cname("GenImageWhiteNoise");
extern fn Image genImagePerlinNoise(int width, int height, int offsetX, int offsetY, float scale) @cname("GenImagePerlinNoise");
extern fn Image genImageCellular(int width, int height, int tileSize) @cname("GenImageCellular");
extern fn Image genImageText(int width, int height, char* text) @cname("GenImageText");
extern fn Image imageCopy(Image image) @cname("ImageCopy");
extern fn Image imageFromImage(Image image, Rectangle rec) @cname("ImageFromImage");
extern fn Image imageFromChannel(Image image, int selectedChannel) @cname("ImageFromChannel");
extern fn Image imageText(char* text, int fontSize, Color color) @cname("ImageText");
extern fn Image imageTextEx(Font font, char* text, float fontSize, float spacing, Color tint) @cname("ImageTextEx");
extern fn void imageFormat(Image* image, int newFormat) @cname("ImageFormat");
extern fn void imageToPOT(Image* image, Color fill) @cname("ImageToPOT");
extern fn void imageCrop(Image* image, Rectangle crop) @cname("ImageCrop");
extern fn void imageAlphaCrop(Image* image, float threshold) @cname("ImageAlphaCrop");
extern fn void imageAlphaClear(Image* image, Color color, float threshold) @cname("ImageAlphaClear");
extern fn void imageAlphaMask(Image* image, Image alphaMask) @cname("ImageAlphaMask");
extern fn void imageAlphaPremultiply(Image* image) @cname("ImageAlphaPremultiply");
extern fn void imageBlurGaussian(Image* image, int blurSize) @cname("ImageBlurGaussian");
extern fn void imageKernelConvolution(Image* image, float* kernel, int kernelSize) @cname("ImageKernelConvolution");
extern fn void imageResize(Image* image, int newWidth, int newHeight) @cname("ImageResize");
extern fn void imageResizeNN(Image* image, int newWidth, int newHeight) @cname("ImageResizeNN");
extern fn void imageResizeCanvas(Image* image, int newWidth, int newHeight, int offsetX, int offsetY, Color fill) @cname("ImageResizeCanvas");
extern fn void imageMipmaps(Image* image) @cname("ImageMipmaps");
extern fn void imageDither(Image* image, int rBpp, int gBpp, int bBpp, int aBpp) @cname("ImageDither");
extern fn void imageFlipVertical(Image* image) @cname("ImageFlipVertical");
extern fn void imageFlipHorizontal(Image* image) @cname("ImageFlipHorizontal");
extern fn void imageRotate(Image* image, int degrees) @cname("ImageRotate");
extern fn void imageRotateCW(Image* image) @cname("ImageRotateCW");
extern fn void imageRotateCCW(Image* image) @cname("ImageRotateCCW");
extern fn void imageColorTint(Image* image, Color color) @cname("ImageColorTint");
extern fn void imageColorInvert(Image* image) @cname("ImageColorInvert");
extern fn void imageColorGrayscale(Image* image) @cname("ImageColorGrayscale");
extern fn void imageColorContrast(Image* image, int contrast) @cname("ImageColorContrast");
extern fn void imageColorBrightness(Image* image, int brightness) @cname("ImageColorBrightness");
extern fn void imageColorReplace(Image* image, Color color, Color replace) @cname("ImageColorReplace");
extern fn void unloadImageColors(Color* colors) @cname("UnloadImageColors");
extern fn void unloadImagePalette(Color* colors) @cname("UnloadImagePalette");
extern fn Rectangle getImageAlphaBorder(Image image, float threshold) @cname("GetImageAlphaBorder");
extern fn Color getImageColor(Image image, int x, int y) @cname("GetImageColor");
extern fn void imageClearBackground(Image* dst, Color color) @cname("ImageClearBackground");
extern fn void imageDrawPixel(Image* dst, int posX, int posY, Color color) @cname("ImageDrawPixel");
extern fn void imageDrawPixelV(Image* dst, Vector2 position, Color color) @cname("ImageDrawPixelV");
extern fn void imageDrawLine(Image* dst, int startPosX, int startPosY, int endPosX, int endPosY, Color color) @cname("ImageDrawLine");
extern fn void imageDrawLineV(Image* dst, Vector2 start, Vector2 end, Color color) @cname("ImageDrawLineV");
extern fn void imageDrawLineEx(Image* dst, Vector2 start, Vector2 end, int thick, Color color) @cname("ImageDrawLineEx");
extern fn void imageDrawLineStrip(Image* dst, Vector2* points, int pointCount, Color color) @cname("ImageDrawLineStrip");
extern fn void imageDrawTriangle(Image* dst, Vector2 v1, Vector2 v2, Vector2 v3, Color color) @cname("ImageDrawTriangle");
extern fn void imageDrawTriangleGradient(
    Image* dst,
    Vector2 v1,
    Vector2 v2,
    Vector2 v3,
    Color c1,
    Color c2,
    Color c3
) @cname("ImageDrawTriangleGradient");
extern fn void imageDrawTriangleLines(Image* dst, Vector2 v1, Vector2 v2, Vector2 v3, Color color) @cname("ImageDrawTriangleLines");
extern fn void imageDrawTriangleFan(Image* dst, Vector2* points, int pointCount, Color color) @cname("ImageDrawTriangleFan");
extern fn void imageDrawTriangleStrip(Image* dst, Vector2* points, int pointCount, Color color) @cname("ImageDrawTriangleStrip");
extern fn void imageDrawRectangle(Image* dst, int posX, int posY, int width, int height, Color color) @cname("ImageDrawRectangle");
extern fn void imageDrawRectangleV(Image* dst, Vector2 position, Vector2 size, Color color) @cname("ImageDrawRectangleV");
extern fn void imageDrawRectangleRec(Image* dst, Rectangle rec, Color color) @cname("ImageDrawRectangleRec");
extern fn void imageDrawRectanglePro(Image* dst, Rectangle rec, Vector2 origin, float rotation, Color color) @cname("ImageDrawRectanglePro");
extern fn void imageDrawRectangleLines(Image* dst, int posX, int posY, int width, int height, Color color) @cname("ImageDrawRectangleLines");
extern fn void imageDrawRectangleLinesEx(Image* dst, Rectangle rec, int thick, Color color) @cname("ImageDrawRectangleLinesEx");
extern fn void imageDrawRectangleGradientEx(
    Image* dst,
    Rectangle rec,
    Color col1,
    Color col2,
    Color col3,
    Color col4
) @cname("ImageDrawRectangleGradientEx");
extern fn void imageDrawCircle(Image* dst, int centerX, int centerY, int radius, Color color) @cname("ImageDrawCircle");
extern fn void imageDrawCircleV(Image* dst, Vector2 center, int radius, Color color) @cname("ImageDrawCircleV");
extern fn void imageDrawCircleLines(Image* dst, int centerX, int centerY, int radius, Color color) @cname("ImageDrawCircleLines");
extern fn void imageDrawCircleLinesV(Image* dst, Vector2 center, int radius, Color color) @cname("ImageDrawCircleLinesV");
extern fn void imageDrawCircleGradient(Image* dst, Vector2 center, float radius, Color inner, Color outer) @cname("ImageDrawCircleGradient");
extern fn void imageDrawImage(Image* dst, Image src, int posX, int posY, Color tint) @cname("ImageDrawImage");
extern fn void imageDrawImageEx(Image* dst, Image src, Vector2 position, float rotation, float scale, Color tint) @cname("ImageDrawImageEx");
extern fn void imageDrawImageRec(Image* dst, Image src, Rectangle srcRec, Vector2 position, Color tint) @cname("ImageDrawImageRec");
extern fn void imageDrawImagePro(
    Image* dst,
    Image src,
    Rectangle srcRec,
    Rectangle dstRec,
    Vector2 origin,
    float rotation,
    Color tint
) @cname("ImageDrawImagePro");
extern fn void imageDrawText(Image* dst, char* text, int posX, int posY, int fontSize, Color color) @cname("ImageDrawText");
extern fn void imageDrawTextEx(
    Image* dst,
    Font font,
    char* text,
    Vector2 position,
    float fontSize,
    float spacing,
    Color tint
) @cname("ImageDrawTextEx");
extern fn void imageDrawTextPro(
    Image* dst,
    Font font,
    char* text,
    Vector2 position,
    Vector2 origin,
    float rotation,
    float fontSize,
    float spacing,
    Color tint
) @cname("ImageDrawTextPro");
extern fn Texture2D loadTexture(char* fileName) @cname("LoadTexture");
extern fn Texture2D loadTextureFromImage(Image image) @cname("LoadTextureFromImage");
extern fn TextureCubemap loadTextureCubemap(Image image, int layout) @cname("LoadTextureCubemap");
extern fn RenderTexture2D loadRenderTexture(int width, int height) @cname("LoadRenderTexture");
extern fn RenderTexture2D loadRenderTextureEx(int width, int height, int format) @cname("LoadRenderTextureEx");
extern fn bool isTextureValid(Texture2D texture) @cname("IsTextureValid");
extern fn void unloadTexture(Texture2D texture) @cname("UnloadTexture");
extern fn bool isRenderTextureValid(RenderTexture2D target) @cname("IsRenderTextureValid");
extern fn void unloadRenderTexture(RenderTexture2D target) @cname("UnloadRenderTexture");
extern fn void updateTexture(Texture2D texture, void* pixels) @cname("UpdateTexture");
extern fn void updateTextureRec(Texture2D texture, Rectangle rec, void* pixels) @cname("UpdateTextureRec");
extern fn void genTextureMipmaps(Texture2D* texture) @cname("GenTextureMipmaps");
extern fn void setTextureFilter(Texture2D texture, int filter) @cname("SetTextureFilter");
extern fn void setTextureWrap(Texture2D texture, int wrap) @cname("SetTextureWrap");
extern fn void drawTexture(Texture2D texture, int posX, int posY, Color tint) @cname("DrawTexture");
extern fn void drawTextureV(Texture2D texture, Vector2 position, Color tint) @cname("DrawTextureV");
extern fn void drawTextureEx(Texture2D texture, Vector2 position, float rotation, float scale, Color tint) @cname("DrawTextureEx");
extern fn void drawTextureRec(Texture2D texture, Rectangle rec, Vector2 position, Color tint) @cname("DrawTextureRec");
extern fn void drawTexturePro(
    Texture2D texture,
    Rectangle srcrec,
    Rectangle dstrec,
    Vector2 origin,
    float rotation,
    Color tint
) @cname("DrawTexturePro");
extern fn void drawTextureNPatch(
    Texture2D texture,
    NPatchInfo nPatchInfo,
    Rectangle dstrec,
    Vector2 origin,
    float rotation,
    Color tint
) @cname("DrawTextureNPatch");
extern fn bool colorIsEqual(Color col1, Color col2) @cname("ColorIsEqual");
extern fn Color fade(Color color, float alpha) @cname("Fade");
extern fn int colorToInt(Color color) @cname("ColorToInt");
extern fn Vector4 colorNormalize(Color color) @cname("ColorNormalize");
extern fn Color colorFromNormalized(Vector4 normalized) @cname("ColorFromNormalized");
extern fn Vector3 colorToHSV(Color color) @cname("ColorToHSV");
extern fn Color colorFromHSV(float hue, float saturation, float value) @cname("ColorFromHSV");
extern fn Color colorTint(Color color, Color tint) @cname("ColorTint");
extern fn Color colorBrightness(Color color, float factor) @cname("ColorBrightness");
extern fn Color colorContrast(Color color, float contrast) @cname("ColorContrast");
extern fn Color colorAlpha(Color color, float alpha) @cname("ColorAlpha");
extern fn Color colorAlphaBlend(Color dst, Color src, Color tint) @cname("ColorAlphaBlend");
extern fn Color colorLerp(Color color1, Color color2, float factor) @cname("ColorLerp");
extern fn Color getColor(uint hexValue) @cname("GetColor");
extern fn Color getPixelColor(void* srcPtr, int format) @cname("GetPixelColor");
extern fn void setPixelColor(void* dstPtr, Color color, int format) @cname("SetPixelColor");
extern fn int getPixelDataSize(int width, int height, int format) @cname("GetPixelDataSize");
extern fn Font getFontDefault() @cname("GetFontDefault");
extern fn Font loadFont(char* fileName) @cname("LoadFont");
extern fn Font loadFontEx(char* fileName, int fontSize, int* codepoints, int codepointCount) @cname("LoadFontEx");
extern fn Font loadFontFromImage(Image image, Color key, int firstChar) @cname("LoadFontFromImage");
extern fn Font loadFontFromMemory(
    char* fileType,
    char* fileData,
    int dataSize,
    int fontSize,
    int* codepoints,
    int codepointCount
) @cname("LoadFontFromMemory");
extern fn bool isFontValid(Font font) @cname("IsFontValid");
extern fn Image genImageFontAtlas(
    GlyphInfo* glyphs,
    Rectangle** glyphRecs,
    int glyphCount,
    int fontSize,
    int padding,
    int packMethod
) @cname("GenImageFontAtlas");
extern fn void unloadFontData(GlyphInfo* glyphs, int glyphCount) @cname("UnloadFontData");
extern fn void unloadFont(Font font) @cname("UnloadFont");
extern fn bool exportFontAsCode(Font font, char* fileName) @cname("ExportFontAsCode");
extern fn void drawFPS(int posX, int posY) @cname("DrawFPS");
extern fn void drawText(char* text, int posX, int posY, int fontSize, Color color) @cname("DrawText");
extern fn void drawTextEx(Font font, char* text, Vector2 position, float fontSize, float spacing, Color tint) @cname("DrawTextEx");
extern fn void drawTextPro(
    Font font,
    char* text,
    Vector2 position,
    Vector2 origin,
    float rotation,
    float fontSize,
    float spacing,
    Color tint
) @cname("DrawTextPro");
extern fn void drawTextCodepoint(Font font, int codepoint, Vector2 position, float fontSize, Color tint) @cname("DrawTextCodepoint");
extern fn void drawTextCodepoints(
    Font font,
    int* codepoints,
    int codepointCount,
    Vector2 position,
    float fontSize,
    float spacing,
    Color tint
) @cname("DrawTextCodepoints");
extern fn void setTextLineSpacing(int spacing) @cname("SetTextLineSpacing");
extern fn int measureText(char* text, int fontSize) @cname("MeasureText");
extern fn Vector2 measureTextEx(Font font, char* text, float fontSize, float spacing) @cname("MeasureTextEx");
extern fn Vector2 measureTextCodepoints(Font font, int* codepoints, int length, float fontSize, float spacing) @cname("MeasureTextCodepoints");
extern fn int getGlyphIndex(Font font, int codepoint) @cname("GetGlyphIndex");
extern fn GlyphInfo getGlyphInfo(Font font, int codepoint) @cname("GetGlyphInfo");
extern fn Rectangle getGlyphAtlasRec(Font font, int codepoint) @cname("GetGlyphAtlasRec");
extern fn void unloadUTF8(char* text) @cname("UnloadUTF8");
extern fn void unloadCodepoints(int* codepoints) @cname("UnloadCodepoints");
extern fn int getCodepointCount(char* text) @cname("GetCodepointCount");
extern fn int getCodepoint(char* text, int* codepointSize) @cname("GetCodepoint");
extern fn int getCodepointNext(char* text, int* codepointSize) @cname("GetCodepointNext");
extern fn int getCodepointPrevious(char* text, int* codepointSize) @cname("GetCodepointPrevious");
extern fn void unloadTextLines(char** text, int lineCount) @cname("UnloadTextLines");
extern fn int textCopy(char* dst, char* src) @cname("TextCopy");
extern fn bool textIsEqual(char* text1, char* text2) @cname("TextIsEqual");
extern fn uint textLength(char* text) @cname("TextLength");
extern fn void textAppend(char* text, char* append, int* position) @cname("TextAppend");
extern fn int textFindIndex(char* text, char* search) @cname("TextFindIndex");
extern fn int textToInteger(char* text) @cname("TextToInteger");
extern fn float textToFloat(char* text) @cname("TextToFloat");
extern fn void drawLine3D(Vector3 startPos, Vector3 endPos, Color color) @cname("DrawLine3D");
extern fn void drawPoint3D(Vector3 position, Color color) @cname("DrawPoint3D");
extern fn void drawCircle3D(Vector3 center, float radius, Vector3 rotationAxis, float rotationAngle, Color color) @cname("DrawCircle3D");
extern fn void drawTriangle3D(Vector3 v1, Vector3 v2, Vector3 v3, Color color) @cname("DrawTriangle3D");
extern fn void drawTriangleStrip3D(Vector3* points, int pointCount, Color color) @cname("DrawTriangleStrip3D");
extern fn void drawCube(Vector3 position, float width, float height, float length, Color color) @cname("DrawCube");
extern fn void drawCubeV(Vector3 position, Vector3 size, Color color) @cname("DrawCubeV");
extern fn void drawCubeWires(Vector3 position, float width, float height, float length, Color color) @cname("DrawCubeWires");
extern fn void drawCubeWiresV(Vector3 position, Vector3 size, Color color) @cname("DrawCubeWiresV");
extern fn void drawSphere(Vector3 centerPos, float radius, Color color) @cname("DrawSphere");
extern fn void drawSphereEx(Vector3 centerPos, float radius, int rings, int slices, Color color) @cname("DrawSphereEx");
extern fn void drawSphereWires(Vector3 centerPos, float radius, int rings, int slices, Color color) @cname("DrawSphereWires");
extern fn void drawCylinder(Vector3 position, float radiusTop, float radiusBottom, float height, int sides, Color color) @cname("DrawCylinder");
extern fn void drawCylinderEx(Vector3 startPos, Vector3 endPos, float startRadius, float endRadius, int sides, Color color) @cname("DrawCylinderEx");
extern fn void drawCylinderWires(
    Vector3 position,
    float radiusTop,
    float radiusBottom,
    float height,
    int sides,
    Color color
) @cname("DrawCylinderWires");
extern fn void drawCylinderWiresEx(
    Vector3 startPos,
    Vector3 endPos,
    float startRadius,
    float endRadius,
    int sides,
    Color color
) @cname("DrawCylinderWiresEx");
extern fn void drawCapsule(Vector3 startPos, Vector3 endPos, float radius, int rings, int slices, Color color) @cname("DrawCapsule");
extern fn void drawCapsuleWires(Vector3 startPos, Vector3 endPos, float radius, int rings, int slices, Color color) @cname("DrawCapsuleWires");
extern fn void drawPlane(Vector3 centerPos, Vector2 size, Color color) @cname("DrawPlane");
extern fn void drawRay(Ray ray, Color color) @cname("DrawRay");
extern fn void drawGrid(int slices, float spacing) @cname("DrawGrid");
extern fn Model loadModel(char* fileName) @cname("LoadModel");
extern fn Model loadModelFromMesh(Mesh mesh) @cname("LoadModelFromMesh");
extern fn bool isModelValid(Model model) @cname("IsModelValid");
extern fn void unloadModel(Model model) @cname("UnloadModel");
extern fn BoundingBox getModelBoundingBox(Model model) @cname("GetModelBoundingBox");
extern fn void drawModel(Model model, Vector3 position, float scale, Color tint) @cname("DrawModel");
extern fn void drawModelEx(Model model, Vector3 position, Vector3 rotationAxis, float rotationAngle, Vector3 scale, Color tint) @cname("DrawModelEx");
extern fn void drawModelWires(Model model, Vector3 position, float scale, Color tint) @cname("DrawModelWires");
extern fn void drawModelWiresEx(
    Model model,
    Vector3 position,
    Vector3 rotationAxis,
    float rotationAngle,
    Vector3 scale,
    Color tint
) @cname("DrawModelWiresEx");
extern fn void drawBoundingBox(BoundingBox box, Color color) @cname("DrawBoundingBox");
extern fn void drawBillboard(Camera camera, Texture2D texture, Vector3 position, float scale, Color tint) @cname("DrawBillboard");
extern fn void drawBillboardRec(
    Camera camera,
    Texture2D texture,
    Rectangle rec,
    Vector3 position,
    Vector2 size,
    Color tint
) @cname("DrawBillboardRec");
extern fn void drawBillboardPro(
    Camera camera,
    Texture2D texture,
    Rectangle rec,
    Vector3 position,
    Vector3 up,
    Vector2 size,
    Vector2 origin,
    float rotation,
    Color tint
) @cname("DrawBillboardPro");
extern fn void uploadMesh(Mesh* mesh, bool dynamic) @cname("UploadMesh");
extern fn void updateMeshBuffer(Mesh mesh, int index, void* data, int dataSize, int offset) @cname("UpdateMeshBuffer");
extern fn void unloadMesh(Mesh mesh) @cname("UnloadMesh");
extern fn void drawMesh(Mesh mesh, Material material, Matrix transform) @cname("DrawMesh");
extern fn void drawMeshInstanced(Mesh mesh, Material material, Matrix* transforms, int instances) @cname("DrawMeshInstanced");
extern fn BoundingBox getMeshBoundingBox(Mesh mesh) @cname("GetMeshBoundingBox");
extern fn void genMeshTangents(Mesh* mesh) @cname("GenMeshTangents");
extern fn bool exportMesh(Mesh mesh, char* fileName) @cname("ExportMesh");
extern fn bool exportMeshAsCode(Mesh mesh, char* fileName) @cname("ExportMeshAsCode");
extern fn Mesh genMeshPoly(int sides, float radius) @cname("GenMeshPoly");
extern fn Mesh genMeshPlane(float width, float length, int resX, int resZ) @cname("GenMeshPlane");
extern fn Mesh genMeshCube(float width, float height, float length) @cname("GenMeshCube");
extern fn Mesh genMeshSphere(float radius, int rings, int slices) @cname("GenMeshSphere");
extern fn Mesh genMeshHemiSphere(float radius, int rings, int slices) @cname("GenMeshHemiSphere");
extern fn Mesh genMeshCylinder(float radius, float height, int slices) @cname("GenMeshCylinder");
extern fn Mesh genMeshCone(float radius, float height, int slices) @cname("GenMeshCone");
extern fn Mesh genMeshTorus(float radius, float size, int radSeg, int sides) @cname("GenMeshTorus");
extern fn Mesh genMeshKnot(float radius, float size, int radSeg, int sides) @cname("GenMeshKnot");
extern fn Mesh genMeshHeightmap(Image heightmap, Vector3 size) @cname("GenMeshHeightmap");
extern fn Mesh genMeshCubicmap(Image cubicmap, Vector3 cubeSize) @cname("GenMeshCubicmap");
extern fn Material loadMaterialDefault() @cname("LoadMaterialDefault");
extern fn bool isMaterialValid(Material material) @cname("IsMaterialValid");
extern fn void unloadMaterial(Material material) @cname("UnloadMaterial");
extern fn void setMaterialTexture(Material* material, int mapType, Texture2D texture) @cname("SetMaterialTexture");
extern fn void setModelMeshMaterial(Model* model, int meshId, int materialId) @cname("SetModelMeshMaterial");
extern fn void updateModelAnimation(Model model, ModelAnimation anim, float frame) @cname("UpdateModelAnimation");
extern fn void updateModelAnimationEx(
    Model model,
    ModelAnimation animA,
    float frameA,
    ModelAnimation animB,
    float frameB,
    float blend
) @cname("UpdateModelAnimationEx");
extern fn void unloadModelAnimations(ModelAnimation* animations, int animCount) @cname("UnloadModelAnimations");
extern fn bool isModelAnimationValid(Model model, ModelAnimation anim) @cname("IsModelAnimationValid");
extern fn bool checkCollisionSpheres(Vector3 center1, float radius1, Vector3 center2, float radius2) @cname("CheckCollisionSpheres");
extern fn bool checkCollisionBoxes(BoundingBox box1, BoundingBox box2) @cname("CheckCollisionBoxes");
extern fn bool checkCollisionBoxSphere(BoundingBox box, Vector3 center, float radius) @cname("CheckCollisionBoxSphere");
extern fn RayCollision getRayCollisionSphere(Ray ray, Vector3 center, float radius) @cname("GetRayCollisionSphere");
extern fn RayCollision getRayCollisionBox(Ray ray, BoundingBox box) @cname("GetRayCollisionBox");
extern fn RayCollision getRayCollisionMesh(Ray ray, Mesh mesh, Matrix transform) @cname("GetRayCollisionMesh");
extern fn RayCollision getRayCollisionTriangle(Ray ray, Vector3 p1, Vector3 p2, Vector3 p3) @cname("GetRayCollisionTriangle");
extern fn RayCollision getRayCollisionQuad(Ray ray, Vector3 p1, Vector3 p2, Vector3 p3, Vector3 p4) @cname("GetRayCollisionQuad");
extern fn void initAudioDevice() @cname("InitAudioDevice");
extern fn void closeAudioDevice() @cname("CloseAudioDevice");
extern fn bool isAudioDeviceReady() @cname("IsAudioDeviceReady");
extern fn void setMasterVolume(float volume) @cname("SetMasterVolume");
extern fn float getMasterVolume() @cname("GetMasterVolume");
extern fn Wave loadWave(char* fileName) @cname("LoadWave");
extern fn Wave loadWaveFromMemory(char* fileType, char* fileData, int dataSize) @cname("LoadWaveFromMemory");
extern fn bool isWaveValid(Wave wave) @cname("IsWaveValid");
extern fn Sound loadSound(char* fileName) @cname("LoadSound");
extern fn Sound loadSoundFromWave(Wave wave) @cname("LoadSoundFromWave");
extern fn Sound loadSoundAlias(Sound source) @cname("LoadSoundAlias");
extern fn bool isSoundValid(Sound sound) @cname("IsSoundValid");
extern fn void updateSound(Sound sound, void* data, int frameCount) @cname("UpdateSound");
extern fn void unloadWave(Wave wave) @cname("UnloadWave");
extern fn void unloadSound(Sound sound) @cname("UnloadSound");
extern fn void unloadSoundAlias(Sound _alias) @cname("UnloadSoundAlias");
extern fn bool exportWave(Wave wave, char* fileName) @cname("ExportWave");
extern fn bool exportWaveAsCode(Wave wave, char* fileName) @cname("ExportWaveAsCode");
extern fn void playSound(Sound sound) @cname("PlaySound");
extern fn void stopSound(Sound sound) @cname("StopSound");
extern fn void pauseSound(Sound sound) @cname("PauseSound");
extern fn void resumeSound(Sound sound) @cname("ResumeSound");
extern fn bool isSoundPlaying(Sound sound) @cname("IsSoundPlaying");
extern fn void setSoundVolume(Sound sound, float volume) @cname("SetSoundVolume");
extern fn void setSoundPitch(Sound sound, float pitch) @cname("SetSoundPitch");
extern fn void setSoundPan(Sound sound, float pan) @cname("SetSoundPan");
extern fn Wave waveCopy(Wave wave) @cname("WaveCopy");
extern fn void waveCrop(Wave* wave, int initFrame, int finalFrame) @cname("WaveCrop");
extern fn void waveFormat(Wave* wave, int sampleRate, int sampleSize, int channels) @cname("WaveFormat");
extern fn void unloadWaveSamples(float* samples) @cname("UnloadWaveSamples");
extern fn Music loadMusicStream(char* fileName) @cname("LoadMusicStream");
extern fn Music loadMusicStreamFromMemory(char* fileType, char* data, int dataSize) @cname("LoadMusicStreamFromMemory");
extern fn bool isMusicValid(Music music) @cname("IsMusicValid");
extern fn void unloadMusicStream(Music music) @cname("UnloadMusicStream");
extern fn void playMusicStream(Music music) @cname("PlayMusicStream");
extern fn bool isMusicStreamPlaying(Music music) @cname("IsMusicStreamPlaying");
extern fn void updateMusicStream(Music music) @cname("UpdateMusicStream");
extern fn void stopMusicStream(Music music) @cname("StopMusicStream");
extern fn void pauseMusicStream(Music music) @cname("PauseMusicStream");
extern fn void resumeMusicStream(Music music) @cname("ResumeMusicStream");
extern fn void seekMusicStream(Music music, float position) @cname("SeekMusicStream");
extern fn void setMusicVolume(Music music, float volume) @cname("SetMusicVolume");
extern fn void setMusicPitch(Music music, float pitch) @cname("SetMusicPitch");
extern fn void setMusicPan(Music music, float pan) @cname("SetMusicPan");
extern fn float getMusicTimeLength(Music music) @cname("GetMusicTimeLength");
extern fn float getMusicTimePlayed(Music music) @cname("GetMusicTimePlayed");
extern fn AudioStream loadAudioStream(uint sampleRate, uint sampleSize, uint channels) @cname("LoadAudioStream");
extern fn bool isAudioStreamValid(AudioStream stream) @cname("IsAudioStreamValid");
extern fn void unloadAudioStream(AudioStream stream) @cname("UnloadAudioStream");
extern fn void updateAudioStream(AudioStream stream, void* data, int frameCount) @cname("UpdateAudioStream");
extern fn bool isAudioStreamProcessed(AudioStream stream) @cname("IsAudioStreamProcessed");
extern fn void playAudioStream(AudioStream stream) @cname("PlayAudioStream");
extern fn void pauseAudioStream(AudioStream stream) @cname("PauseAudioStream");
extern fn void resumeAudioStream(AudioStream stream) @cname("ResumeAudioStream");
extern fn bool isAudioStreamPlaying(AudioStream stream) @cname("IsAudioStreamPlaying");
extern fn void stopAudioStream(AudioStream stream) @cname("StopAudioStream");
extern fn void setAudioStreamVolume(AudioStream stream, float volume) @cname("SetAudioStreamVolume");
extern fn void setAudioStreamPitch(AudioStream stream, float pitch) @cname("SetAudioStreamPitch");
extern fn void setAudioStreamPan(AudioStream stream, float pan) @cname("SetAudioStreamPan");
extern fn void setAudioStreamBufferSizeDefault(int size) @cname("SetAudioStreamBufferSizeDefault");
extern fn void setAudioStreamCallback(AudioStream stream, AudioCallback callback) @cname("SetAudioStreamCallback");
extern fn void attachAudioStreamProcessor(AudioStream stream, AudioCallback processor) @cname("AttachAudioStreamProcessor");
extern fn void detachAudioStreamProcessor(AudioStream stream, AudioCallback processor) @cname("DetachAudioStreamProcessor");
extern fn void attachAudioMixedProcessor(AudioCallback processor) @cname("AttachAudioMixedProcessor");
extern fn void detachAudioMixedProcessor(AudioCallback processor) @cname("DetachAudioMixedProcessor");

///
//////////////////////////////////////////////////////////////////////////////////////////

// NOTE: Enums

// Below: an hardly copied enum, straight from raylib.h
constset Key : inline int
{
    KEY_NULL          = 0,   // Key: NULL, used for no key pressed
                             // Alphanumeric keys
    KEY_APOSTROPHE    = 39,  // Key: '
    KEY_COMMA         = 44,  // Key: ,
    KEY_MINUS         = 45,  // Key: -
    KEY_PERIOD        = 46,  // Key: .
    KEY_SLASH         = 47,  // Key: /
    KEY_ZERO          = 48,  // Key: 0
    KEY_ONE           = 49,  // Key: 1
    KEY_TWO           = 50,  // Key: 2
    KEY_THREE         = 51,  // Key: 3
    KEY_FOUR          = 52,  // Key: 4
    KEY_FIVE          = 53,  // Key: 5
    KEY_SIX           = 54,  // Key: 6
    KEY_SEVEN         = 55,  // Key: 7
    KEY_EIGHT         = 56,  // Key: 8
    KEY_NINE          = 57,  // Key: 9
    KEY_SEMICOLON     = 59,  // Key: ;
    KEY_EQUAL         = 61,  // Key: =
    KEY_A             = 65,  // Key: A | a
    KEY_B             = 66,  // Key: B | b
    KEY_C             = 67,  // Key: C | c
    KEY_D             = 68,  // Key: D | d
    KEY_E             = 69,  // Key: E | e
    KEY_F             = 70,  // Key: F | f
    KEY_G             = 71,  // Key: G | g
    KEY_H             = 72,  // Key: H | h
    KEY_I             = 73,  // Key: I | i
    KEY_J             = 74,  // Key: J | j
    KEY_K             = 75,  // Key: K | k
    KEY_L             = 76,  // Key: L | l
    KEY_M             = 77,  // Key: M | m
    KEY_N             = 78,  // Key: N | n
    KEY_O             = 79,  // Key: O | o
    KEY_P             = 80,  // Key: P | p
    KEY_Q             = 81,  // Key: Q | q
    KEY_R             = 82,  // Key: R | r
    KEY_S             = 83,  // Key: S | s
    KEY_T             = 84,  // Key: T | t
    KEY_U             = 85,  // Key: U | u
    KEY_V             = 86,  // Key: V | v
    KEY_W             = 87,  // Key: W | w
    KEY_X             = 88,  // Key: X | x
    KEY_Y             = 89,  // Key: Y | y
    KEY_Z             = 90,  // Key: Z | z
    KEY_LEFT_BRACKET  = 91,  // Key: [
    KEY_BACKSLASH     = 92,  // Key: '\'
    KEY_RIGHT_BRACKET = 93,  // Key: ]
    KEY_GRAVE         = 96,  // Key: `
                             // Function keys
    KEY_SPACE         = 32,  // Key: Space
    KEY_ESCAPE        = 256, // Key: Esc
    KEY_ENTER         = 257, // Key: Enter
    KEY_TAB           = 258, // Key: Tab
    KEY_BACKSPACE     = 259, // Key: Backspace
    KEY_INSERT        = 260, // Key: Ins
    KEY_DELETE        = 261, // Key: Del
    KEY_RIGHT         = 262, // Key: Cursor right
    KEY_LEFT          = 263, // Key: Cursor left
    KEY_DOWN          = 264, // Key: Cursor down
    KEY_UP            = 265, // Key: Cursor up
    KEY_PAGE_UP       = 266, // Key: Page up
    KEY_PAGE_DOWN     = 267, // Key: Page down
    KEY_HOME          = 268, // Key: Home
    KEY_END           = 269, // Key: End
    KEY_CAPS_LOCK     = 280, // Key: Caps lock
    KEY_SCROLL_LOCK   = 281, // Key: Scroll down
    KEY_NUM_LOCK      = 282, // Key: Num lock
    KEY_PRINT_SCREEN  = 283, // Key: Print screen
    KEY_PAUSE         = 284, // Key: Pause
    KEY_F1            = 290, // Key: F1
    KEY_F2            = 291, // Key: F2
    KEY_F3            = 292, // Key: F3
    KEY_F4            = 293, // Key: F4
    KEY_F5            = 294, // Key: F5
    KEY_F6            = 295, // Key: F6
    KEY_F7            = 296, // Key: F7
    KEY_F8            = 297, // Key: F8
    KEY_F9            = 298, // Key: F9
    KEY_F10           = 299, // Key: F10
    KEY_F11           = 300, // Key: F11
    KEY_F12           = 301, // Key: F12
    KEY_LEFT_SHIFT    = 340, // Key: Shift left
    KEY_LEFT_CONTROL  = 341, // Key: Control left
    KEY_LEFT_ALT      = 342, // Key: Alt left
    KEY_LEFT_SUPER    = 343, // Key: Super left
    KEY_RIGHT_SHIFT   = 344, // Key: Shift right
    KEY_RIGHT_CONTROL = 345, // Key: Control right
    KEY_RIGHT_ALT     = 346, // Key: Alt right
    KEY_RIGHT_SUPER   = 347, // Key: Super right
    KEY_KB_MENU       = 348, // Key: KB menu
                             // Keypad keys
    KEY_KP_0          = 320, // Key: Keypad 0
    KEY_KP_1          = 321, // Key: Keypad 1
    KEY_KP_2          = 322, // Key: Keypad 2
    KEY_KP_3          = 323, // Key: Keypad 3
    KEY_KP_4          = 324, // Key: Keypad 4
    KEY_KP_5          = 325, // Key: Keypad 5
    KEY_KP_6          = 326, // Key: Keypad 6
    KEY_KP_7          = 327, // Key: Keypad 7
    KEY_KP_8          = 328, // Key: Keypad 8
    KEY_KP_9          = 329, // Key: Keypad 9
    KEY_KP_DECIMAL    = 330, // Key: Keypad .
    KEY_KP_DIVIDE     = 331, // Key: Keypad /
    KEY_KP_MULTIPLY   = 332, // Key: Keypad *
    KEY_KP_SUBTRACT   = 333, // Key: Keypad -
    KEY_KP_ADD        = 334, // Key: Keypad +
    KEY_KP_ENTER      = 335, // Key: Keypad Enter
    KEY_KP_EQUAL      = 336, // Key: Keypad =
                             // Android key buttons
    KEY_BACK          = 4,   // Key: Android back button
    KEY_MENU          = 5,   // Key: Android menu button
    KEY_VOLUME_UP     = 24,  // Key: Android volume up button
    KEY_VOLUME_DOWN   = 25,  // Key: Android volume down button
}


constdef Mouse : inline int
{
    MOUSE_BUTTON_LEFT    = 0, // Mouse button left
    MOUSE_BUTTON_RIGHT   = 1, // Mouse button right
    MOUSE_BUTTON_MIDDLE  = 2, // Mouse button middle (pressed wheel)
    MOUSE_BUTTON_SIDE    = 3, // Mouse button side (advanced mouse device)
    MOUSE_BUTTON_EXTRA   = 4, // Mouse button extra (advanced mouse device)
    MOUSE_BUTTON_FORWARD = 5, // Mouse button forward (advanced mouse device)
    MOUSE_BUTTON_BACK    = 6, // Mouse button back (advanced mouse device)

    // Aliases added by me
    LEFT  = 0, // Same as mouse button left
    RIGHT = 1, // Same as mouse button right
}


constdef Hue : inline Color
{
    LIGHTGRAY  = (Color){ 200, 200, 200, 255 }, // Light Gray
    GRAY       = (Color){ 130, 130, 130, 255 }, // Gray
    DARKGRAY   = (Color){ 80, 80, 80, 255 },    // Dark Gray
    YELLOW     = (Color){ 253, 249, 0, 255 },   // Yellow
    GOLD       = (Color){ 255, 203, 0, 255 },   // Gold
    ORANGE     = (Color){ 255, 161, 0, 255 },   // Orange
    PINK       = (Color){ 255, 109, 194, 255 }, // Pink
    RED        = (Color){ 230, 41, 55, 255 },   // Red
    MAROON     = (Color){ 190, 33, 55, 255 },   // Maroon
    GREEN      = (Color){ 0, 228, 48, 255 },    // Green
    LIME       = (Color){ 0, 158, 47, 255 },    // Lime
    DARKGREEN  = (Color){ 0, 117, 44, 255 },    // Dark Green
    SKYBLUE    = (Color){ 102, 191, 255, 255 }, // Sky Blue
    BLUE       = (Color){ 0, 121, 241, 255 },   // Blue
    DARKBLUE   = (Color){ 0, 82, 172, 255 },    // Dark Blue
    PURPLE     = (Color){ 200, 122, 255, 255 }, // Purple
    VIOLET     = (Color){ 135, 60, 190, 255 },  // Violet
    DARKPURPLE = (Color){ 112, 31, 126, 255 },  // Dark Purple
    BEIGE      = (Color){ 211, 176, 131, 255 }, // Beige
    BROWN      = (Color){ 127, 106, 79, 255 },  // Brown
    DARKBROWN  = (Color){ 76, 63, 47, 255 },    // Dark Brown
    WHITE      = (Color){ 255, 255, 255, 255 }, // White
    BLACK      = (Color){ 0, 0, 0, 255 },       // Black
    BLANK      = (Color){ 0, 0, 0, 0 },         // Blank (Transparent)
    MAGENTA    = (Color){ 255, 0, 255, 255 },   // Magenta
    RAYWHITE   = (Color){ 245, 245, 245, 255 }, // Ray's own White (raylib logo)
}


// NOTE: End!


// Btw I edited and translated this mostly by hand, though functions where firstly set up by a python script that added `extern fn` and `ctype("")` automatically.
// Also i just realized this exists: https://github.com/c3lang/vendor/tree/main/libraries/raylib6.c3l
