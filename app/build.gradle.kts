plugins {
 alias(libs.plugins.android.application)
 alias(libs.plugins.kotlin.android)
 alias(libs.plugins.kotlin.compose)
 alias(libs.plugins.ksp)
 alias(libs.plugins.hilt)
}
android {
 namespace = "br.com.saudeemdia"
 compileSdk = 35
 defaultConfig { applicationId = "br.com.saudeemdia"; minSdk = 26; targetSdk = 35; versionCode = 10; versionName = "1.0.0" }
 buildFeatures { compose = true }
 compileOptions { sourceCompatibility = JavaVersion.VERSION_17; targetCompatibility = JavaVersion.VERSION_17 }
 kotlinOptions { jvmTarget = "17" }
}
dependencies {
 implementation(libs.core.ktx); implementation(libs.activity.compose)
 implementation(platform(libs.compose.bom)); implementation(libs.compose.ui); implementation(libs.compose.preview); implementation(libs.material3); debugImplementation(libs.compose.tooling)
 implementation(libs.room.runtime); implementation(libs.room.ktx); ksp(libs.room.compiler)
 implementation(libs.retrofit); implementation(libs.retrofit.gson); implementation(libs.okhttp); implementation(libs.okhttp.logging); implementation(libs.gson)
 implementation(libs.hilt); ksp(libs.hilt.compiler); implementation(libs.hilt.navigation); implementation(libs.work); implementation(libs.coroutines)
 testImplementation(libs.junit)
}
