{
  "schemaVersion": 1,
  "id": "sigmaboy-debug",
  "version": "${version}",
  "name": "Sigmaboy Debug",
  "description": "Meteor Client addon with a Spawner Finder module for loaded mob spawners.",
  "authors": [
    "danimarca17-cmd"
  ],
  "contact": {
    "sources": "https://github.com/danimarca17-cmd/Sigmaboy-Debug"
  },
  "icon": "assets/template/icon.png",
  "environment": "client",
  "entrypoints": {
    "meteor": [
      "com.danimarca17.sigmaboydebug.SigmaboyDebugAddon"
    ]
  },
  "custom": {
    "meteor-client:color": "225,25,25",
    "modmenu": {
      "parent": {
        "id": "meteor-client"
      }
    }
  },
  "depends": {
    "java": ">=${jdk_version}",
    "minecraft": "${minecraft_version}",
    "meteor-client": "*"
  }
}
