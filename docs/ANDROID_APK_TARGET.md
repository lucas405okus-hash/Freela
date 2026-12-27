# Freela FPS — Android APK target

Android is the primary shipping platform. The Unreal migration must be evaluated on a real Android device, not only in the PC editor.

## Project target
- Unreal Engine: 5.7 (chosen so the project can target Android API 35 for current Google Play requirements).
- Android package ID: `com.freela.fps`.
- Minimum Android install API: 26 (Android 8).
- Target API: 35.
- ABI: ARM64.
- Rendering: mobile renderer, Vulkan enabled with OpenGL ES 3.2 fallback.
- Vulkan SM5 / desktop renderer features are not a baseline.
- APK: Development APK for internal device tests; Shipping build for release. Google Play distribution may require an Android App Bundle (AAB), not just APK.

## Build machine requirements
A Windows x64 machine with Unreal Engine 5.7 installed, Android Studio and the matching Android SDK/NDK/JDK toolchain. Use Epic's Android requirements page for exact versions and Turnkey where supported. The GitHub Actions runner label is `self-hosted, Windows, X64, unreal-5-7`; set `UE_ROOT` to the engine install directory and install the Android toolchain on that same machine.

## Visual/performance rules
- Separate PC preview quality from Android runtime quality.
- Prefer baked/static lighting where practical; avoid Lumen as the mobile baseline.
- Use LODs, instancing, cull distances, small material counts, compressed textures and controlled foliage density.
- Profile GPU, CPU, memory, thermals and frame pacing on physical Android hardware.
- Test at least a low/mid-range Android profile and the actual target phone before calling the build ready.
- UI must be touch-first: left movement joystick, right look region, and large fire / aim / reload / jump controls with safe-area spacing.

## APK acceptance gates
1. Unreal Editor target compiles on the native runner.
2. Android Development APK packages without errors.
3. APK installs and launches on a physical ARM64 Android device.
4. Touch controls, orientation, audio, suspend/resume and memory are checked.
5. Capture real gameplay screenshots/video from the device; label each with commit and device.
6. Shipping package and store requirements are checked separately.

## Current status
Project settings are configured for Android API 35 / ARM64 and the project descriptor targets Unreal 5.7. This is configuration, not a built APK. No APK or device test exists yet. Native compilation/package still requires the self-hosted Windows runner with Unreal 5.7 and Android toolchain installed.
