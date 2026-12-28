# apk/

Packaged release APKs are stored here after verified builds. Generated artifacts — do not edit by hand.

## Current Release

- **File**: `dropora-1.0.0.apk`
- **Version**: `1.0.0+1` (`com.example.dropora`)
- **Size**: `56,116,794` bytes (`53.5 MB`)
- **SHA-256**: See `SHA256SUMS.txt` (`5E09C9647F2D711033B33AC69365DE8C84117E3BE70BF2402479B981B7B647FA`)

## Rebuild & Package

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item .\build\app\outputs\flutter-apk\app-release.apk ..\apk\dropora-1.0.0.apk -Force
$hash = (Get-FileHash ..\apk\dropora-1.0.0.apk -Algorithm SHA256).Hash
"$hash  dropora-1.0.0.apk" | Set-Content ..\apk\SHA256SUMS.txt -Encoding ASCII
```

## Verify & Install

```powershell
Get-FileHash .\dropora-1.0.0.apk -Algorithm SHA256
adb install -r .\dropora-1.0.0.apk
```

You can also install directly from `Source-Code/` with `flutter install`.

> **Signing Notice:** Release builds currently use the Flutter debug signing config for testing and verification. Configure a production keystore before publishing to a store.
