#!/bin/bash
set -euo pipefail

J=app/src/main/java/com/toolmousepcm
R=app/src/main/res
mkdir -p $J/{service,cursor,otg,permission} $R/{values,xml,raw,drawable-nodpi} .github/scripts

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

cat > build.gradle.kts << 'EOF'
plugins {
    id("com.android.application") version "8.5.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}
EOF

cat > gradle.properties << 'EOF'
org.gradle.jvmargs=-Xmx3g -Dfile.encoding=UTF-8
org.gradle.parallel=true
org.gradle.caching=true
android.useAndroidX=true
kotlin.code.style=official
android.nonTransitiveRClass=true
EOF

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
            "META-INF/AL2.0", "META-INF/LGPL2.1", "META-INF/DEPENDENCIES",
            "META-INF/LICENSE", "META-INF/NOTICE", "META-INF/*.kotlin_module"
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

cat > app/proguard-rules.pro << 'EOF'
-keep class rikka.shizuku.** { *; }
-keep class moe.shizuku.** { *; }
EOF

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
        android:label="Tool Mouse Pro"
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
            android:screenOrientation="sensorLandscape"
            android:configChanges="orientation|screenSize|screenLayout|smallestScreenSize"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

cat > $R/values/strings.xml << 'EOF'
<resources>
    <string name="app_name">Tool Mouse Pro</string>
    <string name="accessibility_desc">Hỗ trợ kéo tâm và nắn thẳng chuột OTG</string>
</resources>
EOF

cat > $R/xml/accessibility_config.xml << 'EOF'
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

cat > $R/xml/file_paths.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<paths>
    <files-path name="files" path="."/>
</paths>
EOF

cat > $J/App.kt << 'EOF'
package com.toolmousepcm

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build

class App : Application() {
    override fun onCreate() {
        super.onCreate()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val ch = NotificationChannel("tpc", "Tool Mouse Pro", NotificationManager.IMPORTANCE_LOW)
            getSystemService(NotificationManager::class.java).createNotificationChannel(ch)
        }
    }
}
EOF

cat > $J/cursor/Kalman1D.kt << 'EOF'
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

cat > $J/cursor/CursorStabilizer.kt << 'EOF'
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

cat > $J/otg/OtgMonitor.kt << 'EOF'
package com.toolmousepcm.otg

import android.content.Context
import android.hardware.input.InputManager
import android.view.InputDevice

class OtgMonitor(private val context: Context) {
    private val im = context.getSystemService(Context.INPUT_SERVICE) as InputManager

    fun attachedMice(): List<InputDevice> =
        im.inputDeviceIds.toList()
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

cat > $J/permission/ShizukuHelper.kt << 'EOF'
package com.toolmousepcm.permission

import android.content.pm.PackageManager
import rikka.shizuku.Shizuku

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

cat > $J/service/MouseAccessibilityService.kt << 'EOF'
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

cat > $J/service/FloatingService.kt << 'EOF'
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

    companion object { var running = false }

    override fun onCreate() {
        super.onCreate()
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
        otg = OtgMonitor(this)
        otg.register { has ->
            Handler(Looper.getMainLooper()).post {
                button?.text = if (has) "OTG ✔" else "OTG ✘"
            }
        }
        running = true
        startForeground(1, buildNotification())
        addFloatingButton()
    }

    private fun addFloatingButton() {
        if (button != null) return
        val btn = Button(this).apply {
            text = "DRAG"
            alpha = 0.85f
            setOnTouchListener(object : View.OnTouchListener {
                var lastX = 0f
                var lastY = 0f
                override fun onTouch(v: View, e: MotionEvent): Boolean {
                    when (e.action) {
                        MotionEvent.ACTION_DOWN -> { lastX = e.rawX; lastY = e.rawY }
                        MotionEvent.ACTION_MOVE -> {
                            val lp = v.layoutParams as WindowManager.LayoutParams
                            lp.x += (e.rawX - lastX).toInt()
                            lp.y += (e.rawY - lastY).toInt()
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
            WindowManager.LayoutParams.TYPE_PHONE
        val lp = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            type,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT
        )
        lp.gravity = Gravity.TOP or Gravity.START
        lp.x = 100
        lp.y = 300
        wm.addView(btn, lp)
        button = btn
    }

    private fun buildNotification(): Notification =
        NotificationCompat.Builder(this, "tpc")
            .setContentTitle("Tool Mouse Pro")
            .setContentText("Đang chạy nền • Người tạo: Hezpor")
            .setSmallIcon(android.R.drawable.ic_menu_myplaces)
            .setOngoing(true)
            .build()

    override fun onDestroy() {
        super.onDestroy()
        running = false
        button?.let { wm.removeView(it) }
        button = null
    }
}
EOF

cat > $J/MainActivity.kt << 'EOF'
package com.toolmousepcm

import android.content.Intent
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.widget.*
import androidx.appcompat.app.AppCompatActivity
import androidx.appcompat.widget.SwitchCompat
import androidx.core.content.ContextCompat
import com.toolmousepcm.otg.OtgMonitor
import com.toolmousepcm.permission.ShizukuHelper
import com.toolmousepcm.service.FloatingService
import com.toolmousepcm.service.MouseAccessibilityService
import rikka.shizuku.Shizuku

class MainActivity : AppCompatActivity() {

    private lateinit var status: TextView
    private lateinit var swOverlay: SwitchCompat
    private lateinit var swAccess: SwitchCompat
    private lateinit var swShizuku: SwitchCompat
    private lateinit var swFloat: SwitchCompat
    private var video: VideoView? = null

    private val listener = Shizuku.OnRequestPermissionResultListener { code, _ ->
        if (code == ShizukuHelper.REQ_CODE) refreshStatus()
    }

    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()

    private fun box(color: Int) = GradientDrawable().apply {
        setColor(color)
        setCornerRadius(dp(14).toFloat())
        setStroke(dp(1), 0x66FFFFFF)
    }

    private fun label(t: String, size: Float) = TextView(this).apply {
        text = t
        textSize = size
        setTextColor(Color.WHITE)
    }

    private fun gap() = LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = dp(8) }

    private fun column() = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }

    private fun toggle(parent: LinearLayout, t: String, action: (Boolean) -> Unit): SwitchCompat {
        val s = SwitchCompat(this).apply {
            text = t
            textSize = 15f
            setTextColor(Color.WHITE)
            background = box(0x88000000.toInt())
            setPadding(dp(16), dp(14), dp(16), dp(14))
        }
        s.setOnClickListener { action(s.isChecked) }
        parent.addView(s, gap())
        return s
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Trang 1: Quyền
        val permPage = column()
        swOverlay = toggle(permPage, "1. Cấp quyền Overlay") {
            startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:$packageName")))
            refreshStatus()
        }
        swAccess = toggle(permPage, "2. Bật Accessibility") {
            startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
            refreshStatus()
        }
        swShizuku = toggle(permPage, "3. Xin quyền Shizuku") {
            if (!ShizukuHelper.isAlive()) toast("Mở app Shizuku và khởi động service trước")
            else if (ShizukuHelper.hasPermission()) toast("Đã có quyền ✔")
            else ShizukuHelper.requestPermission()
            refreshStatus()
        }

        // Trang 2: Overlay
        val floatPage = column()
        swFloat = toggle(floatPage, "4. Bật Overlay nổi") { on ->
            val i = Intent(this, FloatingService::class.java)
            if (!on) stopService(i)
            else if (!Settings.canDrawOverlays(this)) {
                swFloat.isChecked = false
                toast("Chưa có quyền Overlay")
            } else {
                ContextCompat.startForegroundService(this, i)
                toast("Đã bật overlay")
            }
        }

        // Trang 3: Trạng thái
        val statusPage = column()
        status = label("", 14f).apply {
            background = box(0x88000000.toInt())
            setPadding(dp(16), dp(12), dp(16), dp(12))
        }
        statusPage.addView(status, gap())
        statusPage.addView(Button(this).apply {
            text = "5. Làm mới trạng thái"
            setTextColor(Color.WHITE)
            background = box(0x88000000.toInt())
            setOnClickListener { refreshStatus() }
        })

        // Trang 4: Cài đặt
        val setPage = column()
        setPage.addView(label("Thông báo: Người tạo ra app: Hezpor", 16f))

        val pages = listOf(permPage, floatPage, statusPage, setPage)
        val names = listOf("🔑 Quyền", "🖱 Overlay", "📊 Trạng thái", "ℹ Thông tin")
        val content = FrameLayout(this)
        pages.forEach { content.addView(it) }

        val menu = column().apply { setPadding(0, 0, dp(12), 0) }
        val avatarId = resources.getIdentifier("avatar", "drawable", packageName)
        if (avatarId != 0) menu.addView(ImageView(this).apply {
            setImageResource(avatarId)
            scaleType = ImageView.ScaleType.CENTER_CROP
            background = box(Color.WHITE)
            clipToOutline = true
        }, LinearLayout.LayoutParams(dp(72), dp(72)).apply { gravity = Gravity.CENTER_HORIZONTAL })
        menu.addView(label("Tool Mouse Pro\nby Hezpor", 14f).apply {
            gravity = Gravity.CENTER
            setPadding(0, dp(6), 0, dp(10))
        })

        val tabs = mutableListOf<TextView>()
        fun show(index: Int) {
            pages.forEachIndexed { n, p -> p.visibility = if (n == index) View.VISIBLE else View.GONE }
            tabs.forEachIndexed { n, t ->
                t.background = box(if (n == index) 0xCC5A6B8C.toInt() else 0x77000000)
            }
        }
        names.forEachIndexed { n, name ->
            val tab = label(name, 15f).apply {
                setPadding(dp(14), dp(10), dp(14), dp(10))
                setOnClickListener { show(n) }
            }
            tabs.add(tab)
            menu.addView(tab, gap())
        }
        show(0)

        val panel = LinearLayout(this).apply {
            setPadding(dp(16), dp(16), dp(16), dp(16))
            setBackgroundColor(0x33000000)
        }
        panel.addView(ScrollView(this).apply { addView(menu) }, LinearLayout.LayoutParams(dp(170), -1))
        panel.addView(ScrollView(this).apply { addView(content) }, LinearLayout.LayoutParams(0, -1, 1f))

        val root = FrameLayout(this)
        val videoId = resources.getIdentifier("bg", "raw", packageName)
        if (videoId != 0) {
            val vv = VideoView(this)
            if (Build.VERSION.SDK_INT >= 26) vv.setAudioFocusRequest(AudioManager.AUDIOFOCUS_NONE)
            vv.setVideoURI(Uri.parse("android.resource://$packageName/$videoId"))
            vv.setOnPreparedListener { mp ->
                mp.isLooping = true
                mp.setVolume(1f, 1f)
                vv.post {
                    val s = maxOf(root.width.toFloat() / vv.width, root.height.toFloat() / vv.height)
                    vv.scaleX = s
                    vv.scaleY = s
                }
                vv.start()
            }
            root.addView(vv, FrameLayout.LayoutParams(-1, -1, Gravity.CENTER))
            video = vv
        }
        root.addView(panel)
        setContentView(root)

        if (Build.VERSION.SDK_INT >= 33)
            requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 2)

        runCatching { Shizuku.addRequestPermissionResultListener(listener) }
    }

    override fun onResume() {
        super.onResume()
        video?.start()
        refreshStatus()
    }

    private fun refreshStatus() {
        swOverlay.isChecked = Settings.canDrawOverlays(this)
        swAccess.isChecked = MouseAccessibilityService.instance != null
        swShizuku.isChecked = ShizukuHelper.hasPermission()
        swFloat.isChecked = FloatingService.running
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

# Ảnh -> avatar, video -> nền có tiếng (tải 2 file này lên repo bằng Upload files)
VID=$(find . -path ./app -prune -o -path ./.git -prune -o -type f -iname '*.mp4' -print | sort | head -n 1)
IMG=$(find . -path ./app -prune -o -path ./.git -prune -o -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \) -print | sort | head -n 1)
if [ -z "$VID" ] || [ -z "$IMG" ]; then
  echo "::error::Thiếu file. Video: ${VID:-CHUA CO} | Anh: ${IMG:-CHUA CO}. Hay Upload files roi Commit."
  exit 1
fi
echo "Video: $VID | Avatar: $IMG"
cp "$VID" $R/raw/bg.mp4
if head -c 4 "$IMG" | grep -q PNG; then EXT=png; else EXT=jpg; fi
rm -f $R/drawable-nodpi/avatar.*
cp "$IMG" $R/drawable-nodpi/avatar.$EXT
sed -i 's#@android:drawable/ic_menu_myplaces#@drawable/avatar#' app/src/main/AndroidManifest.xml

echo "✅ All project files generated successfully"
ls -R app/src/main || true
