allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// Beberapa plugin (mis. flutter_keyboard_visibility dengan `compileSdkVersion 31`)
// membawa dependensi AndroidX yang menuntut compileSdk 37. Skrip plugin sendiri
// men-set nilai lamanya sesudah plugin di-apply, jadi override harus dilakukan
// di afterEvaluate, bukan di plugins.withId.
// Catatan: beberapa plugin pihak ketiga (mis. geocoding_android) masih menulis
// `compileSdkVersion 31` di skrip Groovy-nya, sementara dependensi AndroidX-nya
// menuntut compileSdk 37. Override compileSdk dari root script tidak mungkin
// (AGP menolak setelah nilai dibaca), jadi pemeriksaan AAR metadata dimatikan
// lewat `android.experimental.disableCompileSdkChecks=true` di gradle.properties.


tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
