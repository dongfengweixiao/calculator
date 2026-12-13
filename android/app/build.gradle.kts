import java.io.File
import org.gradle.api.DefaultTask
import org.gradle.api.file.DirectoryProperty
import org.gradle.api.provider.Property
import org.gradle.api.tasks.Input
import org.gradle.api.tasks.OutputDirectory
import org.gradle.api.tasks.TaskAction

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "io.github.dongfengweixiao.calculator"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.dongfengweixiao.calculator"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

// wincalc_engine 0.1.1 dynamically links libc++_shared.so on Android without a
// Gradle CMake target; stage libc++_shared.so from the active NDK via AGP's
// Variant API so every ABI split bundles it cleanly.
abstract class StageNdkCppSharedTask : DefaultTask() {
    @get:Input
    abstract val ndkDirPath: Property<String>

    @get:OutputDirectory
    abstract val outputDir: DirectoryProperty

    @TaskAction
    fun stage() {
        val ndkDir = File(ndkDirPath.get())
        val llvmPrebuiltDir = File(ndkDir, "toolchains/llvm/prebuilt")
        val hostDir = llvmPrebuiltDir.listFiles()?.firstOrNull { it.isDirectory }
            ?: error("Android NDK LLVM prebuilt directory not found under $llvmPrebuiltDir")
        val sysrootLib = File(hostDir, "sysroot/usr/lib")
        val abiToTriple = mapOf(
            "arm64-v8a" to "aarch64-linux-android",
            "x86_64" to "x86_64-linux-android",
            "armeabi-v7a" to "arm-linux-androideabi",
            "x86" to "i686-linux-android",
        )
        val destRoot = outputDir.get().asFile
        abiToTriple.forEach { (abi, triple) ->
            val src = File(sysrootLib, "$triple/libc++_shared.so")
            if (src.isFile) {
                val dest = File(destRoot, "$abi/libc++_shared.so")
                dest.parentFile.mkdirs()
                src.copyTo(dest, overwrite = true)
            }
        }
    }
}

androidComponents {
    onVariants { variant ->
        val taskProvider = tasks.register<StageNdkCppSharedTask>(
            "stageNdkCppShared${variant.name.replaceFirstChar { it.uppercase() }}"
        ) {
            ndkDirPath.set(sdkComponents.ndkDirectory.map { it.asFile.absolutePath })
        }
        variant.sources.jniLibs?.addGeneratedSourceDirectory(
            taskProvider,
            StageNdkCppSharedTask::outputDir,
        )
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
