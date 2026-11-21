plugins {
    `java-library`
}

dependencies {
    implementation(project(":engine"))
    implementation(project(":spec-upload"))
    implementation(project(":spec-download"))
    implementation("com.hierynomus:sshj:0.38.0")
    runtimeOnly("org.slf4j:slf4j-nop:2.0.7")

}