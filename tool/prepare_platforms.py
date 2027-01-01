"""Ajusta el proyecto Android que genera `flutter create`."""
from pathlib import Path

manifest = Path("android/app/src/main/AndroidManifest.xml")
text = manifest.read_text(encoding="utf-8")

permissions = """
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-feature android:name="android.software.leanback" android:required="false"/>
    <uses-feature android:name="android.hardware.touchscreen" android:required="false"/>
    <application
        android:usesCleartextTraffic="true"
        android:allowBackup="false"
        android:banner="@mipmap/ic_launcher\""""


def replace(old: str, new: str) -> None:
    global text
    if old not in text:
        raise SystemExit(f"No se encontró en el manifiesto: {old}")
    text = text.replace(old, new, 1)


replace("<application", permissions.lstrip())
replace('android:label="vistaviva"', 'android:label="VistaViva"')
replace(
    '<category android:name="android.intent.category.LAUNCHER"/>',
    '<category android:name="android.intent.category.LAUNCHER"/>\n'
    '                <category android:name="android.intent.category.LEANBACK_LAUNCHER"/>',
)
manifest.write_text(text, encoding="utf-8")
