import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

fun signingValue(propertyKey: String, envKey: String): String? {
    val fromProperties = keystoreProperties.getProperty(propertyKey)?.trim()
    if (!fromProperties.isNullOrEmpty()) {
        return fromProperties
    }
    val fromEnv = System.getenv(envKey)?.trim()
    if (!fromEnv.isNullOrEmpty()) {
        return fromEnv
    }
    return null
}

val releaseStoreFilePath = signingValue("storeFile", "ANDROID_KEYSTORE_PATH")
val releaseStorePassword = signingValue("storePassword", "ANDROID_KEYSTORE_PASSWORD")
val releaseKeyAlias = signingValue("keyAlias", "ANDROID_KEY_ALIAS")
val releaseKeyPassword = signingValue("keyPassword", "ANDROID_KEY_PASSWORD")
val hasReleaseSigning =
    !releaseStoreFilePath.isNullOrEmpty() &&
        !releaseStorePassword.isNullOrEmpty() &&
        !releaseKeyAlias.isNullOrEmpty() &&
        !releaseKeyPassword.isNullOrEmpty()

// 沒有 --build-number 時，Flutter 會給 versionCode = 1；改成 Git 提交數，和 CI 發布用的
// 編號（ADR 0049）同一套，只增不減。有傳 --build-number（含 pubspec 的 +N）就照傳的。
val gitCommitCountVersionCode: Int =
    try {
        providers
            .exec {
                commandLine("git", "rev-list", "--count", "HEAD")
                workingDir = rootProject.projectDir.parentFile
                isIgnoreExitValue = true
            }
            .standardOutput.asText
            .get()
            .trim()
            .toIntOrNull()
            ?.takeIf { it > 1 } ?: 1
    } catch (_: Exception) {
        1
    }
val resolvedVersionCode =
    if (flutter.versionCode > 1) flutter.versionCode else gitCommitCountVersionCode

// Release 不能默默用 debug 金鑰簽（同樣的套件名但簽章不同，手機就無法覆蓋安裝，
// 只能清除資料）。只有真正要建 release 時才報錯，debug/profile 照常可用。
if (!hasReleaseSigning) {
    gradle.taskGraph.whenReady {
        val releaseTask =
            allTasks.firstOrNull { task ->
                task.project == project &&
                    task.name.contains("Release") &&
                    (task.name.startsWith("assemble") ||
                        task.name.startsWith("bundle") ||
                        task.name.startsWith("package") ||
                        task.name.startsWith("install"))
            }
        if (releaseTask != null) {
            throw GradleException(
                "Release signing is not configured; refusing to sign ${releaseTask.name} with the debug " +
                    "keystore. Add android/key.properties (storeFile, storePassword, keyAlias, keyPassword) " +
                    "or set ANDROID_KEYSTORE_PATH, ANDROID_KEYSTORE_PASSWORD, ANDROID_KEY_ALIAS, " +
                    "ANDROID_KEY_PASSWORD. See docs/agents/release.md."
            )
        }
    }
}

android {
    namespace = "com.inkpage.reader"
    compileSdk = 37
    ndkVersion = "28.2.13676358"

    testOptions {
        unitTests.all {
            // Robolectric needs JDK 21 file descriptors for Android 16 and later.
            it.jvmArgs("--add-exports=java.base/jdk.internal.access=ALL-UNNAMED")
            it.javaLauncher.set(javaToolchains.launcherFor {
                languageVersion.set(JavaLanguageVersion.of(21))
            })
            providers.gradleProperty("localAndroidSdks").orNull?.let { directory ->
                it.systemProperty("robolectric.dependency.dir", directory)
            }
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.inkpage.reader"
        minSdk = 24
        targetSdk = 37
        versionCode = resolvedVersionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (hasReleaseSigning) {
                storeFile = file(releaseStoreFilePath!!)
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        debug {
            // The phone may already contain the signed release package. Keep
            // local debug builds installable without replacing its data or
            // requiring the release keystore.
            applicationIdSuffix = ".debug"
        }
        maybeCreate("profile").apply {
            // Keep profile validation in the same isolated package as debug.
            // Flutter's default profile variant otherwise uses the release
            // applicationId, which can make `flutter drive --profile` remove
            // or replace a user's release app before the test starts.
            applicationIdSuffix = ".debug"
            matchingFallbacks += listOf("debug")
        }
        release {
            if (hasReleaseSigning) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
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

dependencies {
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.robolectric:robolectric:4.17")

    // 安裝後讓系統照 src/main/baseline-prof.txt 預先編譯開 App 與觸控的程式；
    // 不經 Google Play 安裝（直接裝 APK）時由它寫入。
    implementation("androidx.profileinstaller:profileinstaller:1.4.1")
}

tasks.register("printVersionCode") {
    doLast {
        println(resolvedVersionCode)
    }
}
