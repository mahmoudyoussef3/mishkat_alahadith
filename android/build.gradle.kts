allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    // Workmanager assumes AGP 9 compiles Kotlin even when the app opts out.
    val needsKotlinPlugin = name == "workmanager_android" && findProperty("android.builtInKotlin") == "false"
    if (needsKotlinPlugin) {
        pluginManager.withPlugin("com.android.library") {
            pluginManager.apply("org.jetbrains.kotlin.android")
        }
    }
    // Both plugins target Java 8, but inlining AndroidX Work helpers requires JVM 11.
    if (name == "home_widget" || needsKotlinPlugin) {
        fun Project.alignJvmTarget() {
            extensions.configure<com.android.build.gradle.LibraryExtension> {
                compileOptions {
                    sourceCompatibility = JavaVersion.VERSION_11
                    targetCompatibility = JavaVersion.VERSION_11
                }
            }
            tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
                compilerOptions.jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11)
            }
        }
        if (state.executed) alignJvmTarget() else afterEvaluate { alignJvmTarget() }
    }
}
subprojects {
    if (name == "flutter_qiblah") {
        // Gradle 9 removed jcenter(). This plugin still calls it in its buildscript
        // and allprojects block, where Maven Central is already configured above.
        val central = buildscript.repositories.mavenCentral()
        extra["jcenter"] = KotlinClosure0({ central })
    }
    if (name in listOf("app", "home_widget")) {
        // Keep the widget plugin on the app's Glance version. Newer previews require API 37.
        configurations.configureEach {
            resolutionStrategy.force("androidx.glance:glance-appwidget:1.1.1")
        }
    }
    if (name in listOf("flutter_compass_v2", "flutter_qiblah", "fluttertoast")) {
        // These plugins hardcode older SDKs. Qiblah must also match its compass dependency.
        pluginManager.withPlugin("com.android.library") {
            extensions.getByType<com.android.build.api.variant.LibraryAndroidComponentsExtension>().finalizeDsl {
                it.compileSdk = 36
            }
        }
    }
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
