import java.io.FileInputStream
import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// No fabricated Firebase project: ordinary builds still work without JSON.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

val decodedDartDefines: Map<String, String> = (project.findProperty("dart-defines") as? String)
    ?.split(",")
    ?.mapNotNull { encoded ->
        if (encoded.isBlank()) return@mapNotNull null
        val raw = String(Base64.getDecoder().decode(encoded), Charsets.UTF_8)
        val idx = raw.indexOf('=')
        if (idx <= 0) null else raw.substring(0, idx) to raw.substring(idx + 1)
    }
    ?.toMap()
    ?: emptyMap()

val analyticsRequested = decodedDartDefines["FIREBASE_ANALYTICS_ENABLED"] == "true"
val adUnitKeys = listOf(
    "ADMOB_ANDROID_BANNER_UNIT_ID",
    "ADMOB_ANDROID_INTERSTITIAL_UNIT_ID",
    "ADMOB_ANDROID_REWARDED_UNIT_ID",
)
val admobAppIdKey = "ADMOB_ANDROID_APP_ID"
val androidAdIdKeys = listOf(admobAppIdKey) + adUnitKeys
val adsRequested = decodedDartDefines["ADS_ENABLED"]?.let { it == "true" }
    ?: androidAdIdKeys.all { !decodedDartDefines[it].isNullOrEmpty() }
val plusRequested = decodedDartDefines["PLUS_ENABLED"]?.let { it == "true" } ?: true
val testAdmobAppId = "ca-app-pub-3940256099942544~3347511713"
val admobAppId = decodedDartDefines[admobAppIdKey]
    ?.takeIf { it.isNotBlank() }
    ?: testAdmobAppId
val customApplicationId = decodedDartDefines["ANDROID_APPLICATION_ID"]
    ?.takeIf { it.isNotBlank() }
    ?: "com.astracue.cosmicdecisions"

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

val hasReleaseTask = gradle.startParameter.taskNames.any {
    it.contains("Release", ignoreCase = true)
}
if (adsRequested && hasReleaseTask) {
    val samplePublisherId = "ca-app-pub-3940256099942544"
    val appIdPattern = Regex("""ca-app-pub-\d+~\d+""")
    val adUnitIdPattern = Regex("""ca-app-pub-\d+/\d+""")
    for (key in androidAdIdKeys) {
        val id = decodedDartDefines[key].orEmpty()
        val pattern = if (key == admobAppIdKey) appIdPattern else adUnitIdPattern
        val publisher = id.substringBefore('~').substringBefore('/')
        if (!pattern.matches(id) || publisher == samplePublisherId) {
            throw GradleException("An Android release with ads enabled requires a production $key.")
        }
    }
    val distinctAdUnitIds = adUnitKeys.map { decodedDartDefines.getValue(it) }.toSet()
    if (distinctAdUnitIds.size != adUnitKeys.size) {
        throw GradleException("Use a separate Android AdMob ad unit ID for each ad format.")
    }
}

android {
    namespace = "com.decisioncompass.decision_compass"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Native SDKs are entirely deactivated in unconfigured/default builds,
        // including before Dart starts and regardless of prior SDK consent.
        manifestPlaceholders["analyticsDeactivated"] =
            (!analyticsRequested || !file("google-services.json").exists()).toString()
        manifestPlaceholders["admobAppId"] = admobAppId
        // Default Play Store package ID for "AstraCue: Cosmic Decisions";
        // override with --dart-define=ANDROID_APPLICATION_ID=... if needed.
        applicationId = customApplicationId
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

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = keystoreProperties.getProperty("storeFile")
                    ?.trim()
                    ?.takeIf { it.isNotEmpty() }
                    ?.let { path -> file(path).takeIf { it.exists() } ?: rootProject.file(path) }
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Room's generated database is instantiated through reflection by
            // WorkManager before Flutter starts. Preserve its no-arg constructor.
            proguardFiles("proguard-rules.pro")
            // Picks up mobile_app/android/key.properties when present; falls back
            // to debug keys only when key.properties is absent during dev testing.
            signingConfig = signingConfigs.findByName("release")
                ?: signingConfigs.getByName("debug")
        }
    }

    when {
        !adsRequested && !plusRequested ->
            sourceSets.getByName("release").manifest.srcFile("src/noAdsNoPlus/AndroidManifest.xml")
        !adsRequested ->
            sourceSets.getByName("release").manifest.srcFile("src/noAds/AndroidManifest.xml")
        !plusRequested ->
            sourceSets.getByName("release").manifest.srcFile("src/noPlus/AndroidManifest.xml")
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
    // Device-wide Action Guidance count that survives reinstall (see
    // lib/data/guidance_lock_store.dart).
    implementation("com.google.android.gms:play-services-auth-blockstore:16.4.0")
}
