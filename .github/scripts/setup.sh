#!/bin/bash
set -euo pipefail

# =========================================================
# [0] ANDROID SDK SETUP (FIX CHÍNH)
# =========================================================
export ANDROID_HOME="${ANDROID_HOME:-$HOME/android-sdk}"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

echo "▶ ANDROID_HOME = $ANDROID_HOME"

mkdir -p "$ANDROID_HOME/cmdline-tools"

# Tải commandline-tools nếu thiếu
if [ ! -d "$ANDROID_HOME/cmdline-tools/latest" ]; then
    echo "▶ Downloading Android cmdline-tools..."
    CMDLINE_URL="https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
    TMP_ZIP="/tmp/cmdline-tools.zip"
    curl -fsSL -o "$TMP_ZIP" "$CMDLINE_URL"
    unzip -q "$TMP_ZIP" -d "$ANDROID_HOME/cmdline-tools"
    mv "$ANDROID_HOME/cmdline-tools/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
    rm -f "$TMP_ZIP"
fi

# Cấp quyền + chấp nhận license
chmod +x "$ANDROID_HOME/cmdline-tools/latest/bin/"* || true
yes | "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" --licenses >/dev/null 2>&1 || true

# Cài platform + build-tools khớp compileSdk 34
"$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" --install --sdk_root="$ANDROID_HOME" \
    "platform-tools" \
    "platforms;android-34" \
    "build-tools;34.0.0" >/dev/null

echo "✅ Android SDK ready at $ANDROID_HOME"

# =========================================================
# [1] TẠO CẤU TRÚC THƯ MỤC
# =========================================================
mkdir -p app/src/main/java/com/toolmousepcm/{service,cursor,otg,permission}
mkdir -p app/src/main/res/{values,xml}
mkdir -p .github/scripts

# =========================================================
# [2] local.properties (FIX Gradle không tìm thấy SDK)
# =========================================================
echo "sdk.dir=$ANDROID_HOME" > local.properties
echo "▶ Wrote local.properties → sdk.dir=$ANDROID_HOME"

# ===================== settings.gradle.kts =====================
cat > settings.gradle.kts << 'EOF'
pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google(); mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }
}
rootProject.name = "ToolMousePCM"
include(":app")
EOF

# ===================== build.gradle.kts (root) =====================
cat > build.gradle.kts << 'EOF'
plugins {
    id("com.android.application") version "8.5.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}
EOF

# ===================== gradle.properties =====================
cat > gradle.properties << 'EOF'
org.gradle.jvmargs=-Xmx3g -Dfile.encoding=UTF-8
org.gradle.parallel=true
org.gradle.caching=true
android.useAndroidX=true
kotlin.code.style=official
android.nonTransitiveRClass=true
EOF

# ===================== app/build.gradle.kts =====================
cat > app/build.gradle.kts << 'EOF'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.toolmousepcm"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.toolmousepcm"
        minSdk = 24
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release { isMinifyEnabled = false }
        debug { isMinifyEnabled = false }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }

    packaging {
        resources.excludes += listOf(
            "META-INF/AL2.0",
            "META-INF/LGPL2.1",
            "META-INF/DEPENDENCIES",
            "META-INF/LICENSE",
            "META-INF/NOTICE",
            "META-INF/*.kotlin_module"
        )
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")
    implementation("androidx.constraintlayout:constraintlayout:2.1.4")
    implementation("dev.rikka.shizuku:api:13.1.5")
    implementation("dev.rikka.shizuku:provider:13.1.5")
}
EOF

# ===================== app/proguard-rules.pro =====================
cat > app/proguard-rules.pro << 'EOF'
-keep class rikka.shizuku.** { *; }
-keep class moe.shizuku.** { *; }
EOF

# ===================== AndroidManifest.xml =====================
cat > app/src/main/AndroidManifest.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_DATA_SYNC"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.VIBRATE"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>

    <uses-feature android:name="android.hardware.usb.host" android:required="false"/>

    <application
        android:name=".App"
        android:allowBackup="true"
        android:label="Tool Mouse PCM"
        android:icon="@android:drawable/ic_menu_myplaces"
        android:theme="@style/Theme.AppCompat.DayNight.NoActionBar">

        <provider
            android:name="rikka.shizuku.ShizukuProvider"
            android:authorities="${applicationId}.shizuku"
            android:multiprocess="false"
            android:enabled="true"
            android:exported="true"
            android:permission="android.permission.INTERACT_ACROSS_USERS_FULL"/>

        <service
            android:name=".service.MouseAccessibilityService"
            android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE"
            android:exported="true">
            <intent-filter>
                <action android:name="android.accessibilityservice.AccessibilityService"/>
            </intent-filter>
            <meta-data
                android:name="android.accessibilityservice"
                android:resource="@xml/accessibility_config"/>
        </service>

        <service
            android:name=".service.FloatingService"
            android:foregroundServiceType="dataSync"
            android:exported="false"/>

        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

# ===================== res/values/strings.xml =====================
cat > app/src/main/res/values/strings.xml << 'EOF'
<resources>
    <string name="app_name">Tool Mouse PCM</string>
    <string name="accessibility_desc">Hỗ trợ kéo tâm và nắn thẳng chuột OTG</string>
</resources>
EOF

# ===================== res/xml/accessibility_config.xml =====================
cat > app/src/main/res/xml/accessibility_config.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<accessibility-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:accessibilityEventTypes="typeAllMask"
    android:accessibilityFeedbackType="feedbackGeneric"
    android:accessibilityFlags="flagDefault|flagRetrieveInteractiveWindows|flagRequestFilterKeyEvents"
    android:canPerformGestures="true"
    android:canRequestFilterKeyEvents="true"
    android:canRetrieveWindowContent="true"
    android:notificationTimeout="50"
    android:description="@string/accessibility_desc"/>
EOF

# ===================== App.kt =====================
cat > app/src/main/java/com/toolmousepcm/App.kt << 'EOF'
package com.toolmousepcm

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build

class App : Application() {
    override fun onCreate() {
        super.onCreate()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val ch = NotificationChannel("tpc", "Tool Mouse PCM", NotificationManager.IMPORTANCE_LOW)
            getSystemService(NotificationManager::class.java).createNotificationChannel(ch)
        }
    }
}
EOF

# ===================== Kalman1D.kt =====================
cat > app/src/main/java/com/toolmousepcm/cursor/Kalman1D.kt << 'EOF'
package com.toolmousepcm.cursor

class Kalman1D(private val q: Float, private val r: Float) {
    private var x = 0f
    private var p = 1f
    private var init = false

    fun update(m: Float): Float {
        if (!init) { x = m; init = true; return x }
        p += q
        val k = p / (p + r)
        x += k * (m - x)
        p *= (1f - k)
        return x
    }
}
EOF

# ===================== CursorStabilizer.kt =====================
cat > app/src/main/java/com/toolmousepcm/cursor/CursorStabilizer.kt << 'EOF'
package com.toolmousepcm.cursor

import kotlin.math.hypot

class CursorStabilizer {
    var smoothingFactor: Float = 0.35f
    var deadzoneRadius: Float = 3f
    var snapToCenter: Boolean = true
    var snapStrength: Float = 0.7f
    var centerX: Float = 0f
    var centerY: Float = 0f

    private var lastX = 0f
    private var lastY = 0f
    private var isDown = false
    private val kfX = Kalman1D(0.05f, 0.8f)
    private val kfY = Kalman1D(0.05f, 0.8f)

    fun setCenter(x: Float, y: Float) { centerX = x; centerY = y }

    fun onDown(x: Float, y: Float) {
        isDown = true
        lastX = x; lastY = y
        kfX.update(x); kfY.update(y)
    }

    fun onUp() { isDown = false }

    fun onMove(rawX: Float, rawY: Float): Pair<Float, Float> {
        var x = kfX.update(rawX)
        var y = kfY.update(rawY)

        if (!isDown && hypot(x - lastX, y - lastY) < deadzoneRadius) {
            return lastX to lastY
        }

        if (isDown && snapToCenter) {
            x = x * (1f - snapStrength) + centerX * snapStrength
            y = y * (1f - snapStrength) + centerY * snapStrength
        }

        lastX = x; lastY = y
        return x to y
    }
}
EOF

# ===================== OtgMonitor.kt =====================
cat > app/src/main/java/com/toolmousepcm/otg/OtgMonitor.kt << 'EOF'
package com.toolmousepcm.otg

import android.content.Context
import android.hardware.input.InputManager
import android.view.InputDevice

class OtgMonitor(private val context: Context) {
    private val im = context.getSystemService(Context.INPUT_SERVICE) as InputManager

    fun attachedMice(): List<InputDevice> =
        im.inputDeviceIds
            .mapNotNull { im.getInputDevice(it) }
            .filter { (it.sources and InputDevice.SOURCE_MOUSE) == InputDevice.SOURCE_MOUSE }

    fun hasOtgMouse(): Boolean = attachedMice().isNotEmpty()

    fun register(onChange: (Boolean) -> Unit) {
        im.registerInputDeviceListener(object : InputManager.InputDeviceListener {
            override fun onInputDeviceAdded(deviceId: Int) = onChange(hasOtgMouse())
            override fun onInputDeviceRemoved(deviceId: Int) = onChange(hasOtgMouse())
            override fun onInputDeviceChanged(deviceId: Int) = onChange(hasOtgMouse())
        }, null)
    }
}
EOF

# ===================== ShizukuHelper.kt =====================
cat > app/src/main/java/com/toolmousepcm/permission/ShizukuHelper.kt << 'EOF'
package com.toolmousepcm.permission

import android.content.pm.PackageManager
import dev.rikka.shizuku.Shizuku

object ShizukuHelper {
    const val REQ_CODE = 1001

    fun isAlive(): Boolean = runCatching { Shizuku.pingBinder() }.getOrDefault(false)

    fun hasPermission(): Boolean {
        if (!isAlive()) return false
        if (Shizuku.isPreV11()) return true
        return runCatching {
            Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED
        }.getOrDefault(false)
    }

    fun requestPermission() {
        if (!isAlive()) return
        if (Shizuku.isPreV11()) return
        runCatching { Shizuku.requestPermission(REQ_CODE) }
    }
}
EOF

# ===================== MouseAccessibilityService.kt =====================
cat > app/src/main/java/com/toolmousepcm/service/MouseAccessibilityService.kt << 'EOF'
package com.toolmousepcm.service

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent
import com.toolmousepcm.cursor.CursorStabilizer

class MouseAccessibilityService : AccessibilityService() {
    val stabilizer = CursorStabilizer()

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {}

    override fun onInterrupt() {}

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        val dm = resources.displayMetrics
        stabilizer.setCenter(dm.widthPixels / 2f, dm.heightPixels / 2f)
    }

    override fun onDestroy() {
        instance = null
        super.onDestroy()
    }

    companion object {
        @Volatile
        var instance: MouseAccessibilityService? = null
            private set
    }
}
EOF

# ===================== FloatingService.kt =====================
cat > app/src/main/java/com/toolmousepcm/service/FloatingService.kt << 'EOF'
package com.toolmousepcm.service

import android.app.Notification
import android.app.Service
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.Button
import androidx.core.app.NotificationCompat
import com.toolmousepcm.otg.OtgMonitor

class FloatingService : Service() {
    private lateinit var wm: WindowManager
    private var button: Button? = null
    private lateinit var otg: OtgMonitor

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
        otg = OtgMonitor(this)
        otg.register { has ->
            Handler(Looper.getMainLooper()).post {
                button?.text = if (has) "OTG ✔" else "OTG ✘"
            }
        }
        startForeground(1, buildNotification())
        addFloatingButton()
    }

    private fun addFloatingButton() {
        val btn = Button(this).apply {
            text = "DRAG"
            alpha = 0.85f
            setOnTouchListener(object : View.OnTouchListener {
                var lastX = 0f; var lastY = 0f
                override fun onTouch(v: View, e: MotionEvent): Boolean {
                    when (e.action) {
                        MotionEvent.ACTION_DOWN -> {
                            lastX = e.rawX; lastY = e.rawY
                        }
                        MotionEvent.ACTION_MOVE -> {
                            val lp = v.layoutParams as WindowManager.LayoutParams
                            lp.x -= (e.rawX - lastX).toInt()
                            lp.y -= (e.rawY - lastY).toInt()
                            lastX = e.rawX; lastY = e.rawY
                            wm.updateViewLayout(v, lp)
                        }
                    }
                    return true
                }
            })
        }
        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        else
            @Suppress("DEPRECATION") WindowManager.LayoutParams.TYPE_PHONE

        val lp = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            type,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = 100; y = 300
        }
        wm.addView(btn, lp)
        button = btn
    }

    private fun buildNotification(): Notification =
        NotificationCompat.Builder(this, "tpc")
            .setContentTitle("Tool Mouse PCM")
            .setContentText("Đang chạy nền")
            .setSmallIcon(android.R.drawable.ic_menu_myplaces)
            .setOngoing(true)
            .build()

    override fun onDestroy() {
        super.onDestroy()
        button?.let { wm.removeView(it) }
    }
}
EOF

# ===================== MainActivity.kt =====================
cat > app/src/main/java/com/toolmousepcm/MainActivity.kt << 'EOF'
package com.toolmousepcm

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import com.toolmousepcm.otg.OtgMonitor
import com.toolmousepcm.permission.ShizukuHelper
import com.toolmousepcm.service.FloatingService
import com.toolmousepcm.service.MouseAccessibilityService
import dev.rikka.shizuku.Shizuku

class MainActivity : AppCompatActivity() {

    private lateinit var status: TextView

    private val listener = Shizuku.OnRequestPermissionResultListener { code, _ ->
        if (code == ShizukuHelper.REQ_CODE) refreshStatus()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(48, 96, 48, 48)
        }

        status = TextView(this).apply {
            textSize = 14f
            setPadding(0, 0, 0, 32)
        }
        layout.addView(status)

        layout.addView(makeBtn("1. Cấp quyền Overlay") {
            startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:$packageName")))
        })
        layout.addView(makeBtn("2. Bật Accessibility") {
            startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
        })
        layout.addView(makeBtn("3. Xin quyền Shizuku") {
            if (!ShizukuHelper.isAlive()) toast("Mở app Shizuku và khởi động service trước")
            else if (ShizukuHelper.hasPermission()) toast("Đã có quyền ✔")
            else ShizukuHelper.requestPermission()
        })
        layout.addView(makeBtn("4. Bật Overlay nổi") {
            if (!Settings.canDrawOverlays(this)) toast("Chưa có quyền Overlay")
            else {
                startForegroundService(Intent(this, FloatingService::class.java))
                toast("Đã bật overlay")
            }
        })
        layout.addView(makeBtn("5. Làm mới trạng thái") { refreshStatus() })

        setContentView(ScrollView(this).apply { addView(layout) })

        runCatching { Shizuku.addRequestPermissionResultListener(listener) }
        refreshStatus()
    }

    private fun makeBtn(text: String, action: () -> Unit) =
        Button(this).apply { this.text = text; setOnClickListener { action() } }

    private fun refreshStatus() {
        val otg = OtgMonitor(this)
        val sb = StringBuilder()
        sb.appendLine("Overlay: " + if (Settings.canDrawOverlays(this)) "✔" else "✘")
        sb.appendLine("Accessibility: " + if (MouseAccessibilityService.instance != null) "✔" else "✘")
        sb.appendLine("Shizuku alive: " + ShizukuHelper.isAlive())
        sb.appendLine("Shizuku perm: " + ShizukuHelper.hasPermission())
        sb.appendLine("OTG mouse: " + if (otg.hasOtgMouse()) "✔" else "✘")
        sb.appendLine("Android: " + Build.VERSION.SDK_INT)
        status.text = sb
    }

    private fun toast(msg: String) = Toast.makeText(this, msg, Toast.LENGTH_SHORT).show()

    override fun onDestroy() {
        runCatching { Shizuku.removeRequestPermissionResultListener(listener) }
        super.onDestroy()
    }
}
EOF

# ===================== Security exception fix =====================
cat > app/src/main/res/xml/file_paths.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<paths>
    <files-path name="files" path="."/>
</paths>
EOF

echo "✅ All project files generated successfully"
ls -R app/src/main || true
