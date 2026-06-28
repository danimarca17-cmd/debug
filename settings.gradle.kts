plugins {
    // 1.21.11 is the last *obfuscated* Minecraft version, so we need the
    // "-remap" variant of the Loom plugin (used for 1.21.11 and older).
    // 26.1+ uses the plain "net.fabricmc.fabric-loom" id instead.
    alias(libs.plugins.fabric.loom.remap)
}

base {
    archivesName = properties["archives_base_name"] as String
    version = libs.versions.mod.version.get()
    group = properties["maven_group"] as String
}

repositories {
    maven {
        name = "meteor-maven"
        url = uri("https://maven.meteordev.org/releases")
    }
    maven {
        name = "meteor-maven-snapshots"
        url = uri("https://maven.meteordev.org/snapshots")
    }
}

dependencies {
    // Fabric
    minecraft(libs.minecraft)
    // 1.21.11 is obfuscated, so we need a mappings dependency. We use Mojang's
    // official mappings (instead of Yarn) because the addon code already uses
    // official names (net.minecraft.core, net.minecraft.world.level... etc.),
    // so nothing in src/ needs to be renamed.
    mappings(loom.officialMojangMappings())
    // modImplementation (not implementation) so Loom remaps it for the obfuscated runtime.
    modImplementation(libs.fabric.loader)

    // Meteor
    modImplementation(libs.meteor.client)
}

java {
    toolchain {
        languageVersion.set(JavaLanguageVersion.of(libs.versions.jdk.get().toInt()))
    }
}

fun toMinecraftCompat(version: String): String {
    // New scheme (e.g. 26.1, 26.1.1, 26.1.2): hotfixes within the same "drop"
    // stay compatible with each other, so accept any patch of that drop.
    val newScheme = Regex("""^(\d{2})\.([1-9]\d*)(?:\.([1-9]\d*))?$""").matchEntire(version)
    if (newScheme != null) {
        val (year, drop, _) = newScheme.destructured
        return "~$year.$drop"
    }

    // Classic scheme (e.g. 1.21.11): each release here can include breaking
    // API changes, so pin to the exact version instead of widening it.
    val classicScheme = Regex("""^1\.\d+(?:\.\d+)?$""").matchEntire(version)
    if (classicScheme != null) {
        return version
    }

    error("Invalid Minecraft version format: $version. Expected YY.D[.H] or 1.X[.Y]")
}

tasks {
    processResources {
        val propertyMap = mapOf(
            "version" to project.version,
            "minecraft_version" to toMinecraftCompat(libs.versions.minecraft.get()),
            "jdk_version" to libs.versions.jdk.get(),
        )

        inputs.properties(propertyMap)
        filesMatching("fabric.mod.json") {
            expand(propertyMap)
        }
    }

    jar {
        inputs.property("archivesName", project.base.archivesName.get())

        from("LICENSE") {
            rename { "${it}_${inputs.properties["archivesName"]}" }
        }
    }

    withType<JavaCompile>().configureEach {
        options.compilerArgs.addAll(
            listOf(
                "-Xlint:deprecation",
                "-Xlint:unchecked"
            )
        )
    }
}
