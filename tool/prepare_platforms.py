"""Ajusta los proyectos que genera `flutter create`: íconos y manifiesto Android."""
import shutil
from pathlib import Path

if Path("windows/runner/resources").is_dir():
    shutil.copy("assets/icons/app.ico", "windows/runner/resources/app_icon.ico")

if not Path("android").is_dir():
    raise SystemExit(0)

for density, size in (("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)):
    shutil.copy(f"assets/icons/icon-{size}.png",
                f"android/app/src/main/res/mipmap-{density}/ic_launcher.png")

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
