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
// home_widget hardcodes JVM target 1.8, but its androidx.work dependency is compiled for
// JVM 11, so inlining WorkManager helpers fails. Align the plugin with the app's JVM 11 target.
subprojects {
    if (name == "home_widget") {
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
    if (name in listOf("app", "home_widget")) {
        // Keep the widget plugin on the app's Glance version. Newer previews require API 37.
        configurations.configureEach {
            resolutionStrategy.force("androidx.glance:glance-appwidget:1.1.1")
        }
    }
    if (name in listOf("flutter_compass_v2", "fluttertoast")) {
        // These plugins hardcode API 33, but their AndroidX dependencies require API 34 or newer.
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
