# Irisgram

Irisgram is an unofficial Android client for Telegram.

This repository contains the Irisgram application source, Android build configuration, and required third-party components. The project is being developed under the Irisgram name; additional Irisgram-specific features will be introduced incrementally.

## Application identity

- Display name: **Irisgram**
- Android application ID: `com.irisgram.messenger`

Some internal source packages, resource directory names, and compatibility identifiers are retained from included upstream components. They are implementation details and have not been mass-renamed because doing so without a complete migration could break builds, account integration, notifications, or app behavior.

## Build requirements

- Android Studio 2025.1.4
- Android SDK 36
- Android NDK 27.2.12479018
- Git with submodule support

## Restore Git submodules

The ZIP format does not preserve Git submodule commit pointers. After creating the Git repository and extracting these files, run:

```bash
bash scripts/restore-submodules.sh
```

This restores the submodule links declared in `.gitmodules`. It requires Git and an internet connection and may take some time.

Then commit and push the restored submodule pointers:

```bash
git add .gitmodules TMessagesProj TMessagesProj_Modules
git commit -m "Restore submodules"
git push
```

## Firebase setup

The included Firebase configuration files must be reviewed and replaced with configuration for an app registered under `com.irisgram.messenger` before production use. Configure Firebase Cloud Messaging if push notifications are required. Do not publish private signing keys, passwords, or service credentials.

## Build

1. Restore Git submodules.
2. Open the project root in Android Studio.
3. Configure Firebase and signing credentials for your own app.
4. Sync Gradle and build the required variant.

## License and notices

This project includes code distributed under GPL-2.0 and other third-party licenses. The `LICENSE` file and existing copyright, license, and author notices in source files must be retained. Review the applicable license terms and provide the corresponding source when distributing modified binaries.
