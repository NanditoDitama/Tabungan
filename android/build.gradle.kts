// --- BAGIAN INI UNTUK DOWNLOAD DRIVER/PLUGIN GOOGLE ---
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // Ini driver wajib untuk Firebase agar bisa jalan di Android
            
        classpath("com.google.gms:google-services:4.4.0")
        classpath("com.android.tools.build:gradle:8.1.0") // Sesuaikan versi gradle jika perlu
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.8.22") // Sesuaikan versi kotlin
    }
}

// --- BAGIAN INI UNTUK SEMUA SUB-PROJECT ---
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// --- BAGIAN STANDAR FLUTTER (JANGAN DIUBAH) ---
val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}