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
</resources>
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

cat > $J/service/FloatingService.kt << 'EOF'
package com.toolmousepcm.service

import android.app.Service
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.os.IBinder
import android.view.*
import android.widget.*
import androidx.core.app.NotificationCompat
import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.abs

class FloatingService : Service() {
    private lateinit var wm: WindowManager
    private var bubble: View? = null
    private var editor: FrameLayout? = null
    private var selected: TextView? = null
    private val prefs by lazy { getSharedPreferences("map", MODE_PRIVATE) }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
        startForeground(1, NotificationCompat.Builder(this, "tpc")
            .setContentTitle("Tool Mouse Pro")
            .setContentText("Trình đặt phím đang chạy • Người tạo: Hezpor")
            .setSmallIcon(android.R.drawable.ic_menu_edit)
            .build())
        showBubble()
    }

    private fun round(color: Int) = GradientDrawable().apply {
        setColor(color)
        setCornerRadius(200f)
        setStroke(4, 0xFF00E5FF.toInt())
    }

    private fun chip(t: String, color: Int) = TextView(this).apply {
        text = t
        textSize = 14f
        gravity = Gravity.CENTER
        setTextColor(Color.WHITE)
        background = round(color)
        setPadding(24, 16, 24, 16)
    }

    private fun params(w: Int, h: Int, flags: Int) = WindowManager.LayoutParams(
        w, h, WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY, flags, PixelFormat.TRANSLUCENT
    ).apply { gravity = Gravity.TOP or Gravity.START }

    // Kéo thả; chạm nhẹ thì gọi tap
    private fun drag(v: View, pos: () -> Pair<Float, Float>, move: (Float, Float) -> Unit, tap: () -> Unit) {
        var dx = 0f; var dy = 0f; var sx = 0f; var sy = 0f; var moved = false
        v.setOnTouchListener { _, e ->
            when (e.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    val p = pos()
                    sx = e.rawX; sy = e.rawY
                    dx = p.first - sx; dy = p.second - sy
                    moved = false
                }
                MotionEvent.ACTION_MOVE -> {
                    if (abs(e.rawX - sx) > 10 || abs(e.rawY - sy) > 10) moved = true
                    if (moved) move(e.rawX + dx, e.rawY + dy)
                }
                MotionEvent.ACTION_UP -> if (!moved) tap()
            }
            true
        }
    }

    private fun showBubble() {
        val v = chip("⌨", 0xCC222222.toInt())
        val lp = params(-2, -2, WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE).apply { x = 40; y = 200 }
        drag(v, { lp.x.toFloat() to lp.y.toFloat() }, { x, y ->
            lp.x = x.toInt(); lp.y = y.toInt()
            wm.updateViewLayout(v, lp)
        }) { openEditor() }
        wm.addView(v, lp)
        bubble = v
    }

    private fun addKey(root: FrameLayout, type: String, name: String, x: Float, y: Float, size: Int = 0) {
        val d = if (size > 0) size else if (type == "joy") 260 else 130
        val v = chip(name, 0x88006978.toInt())
        v.tag = type
        root.addView(v, FrameLayout.LayoutParams(d, d))
        v.x = x; v.y = y
        drag(v, { v.x to v.y }, { nx, ny -> v.x = nx; v.y = ny }) {
            selected?.background = round(0x88006978.toInt())
            selected = v
            v.background = round(0xCCFF2D75.toInt())
        }
    }

    private fun openEditor() {
        bubble?.let { wm.removeView(it) }
        bubble = null
        val root = object : FrameLayout(this) {
            // Chọn một nút rồi bấm phím trên bàn phím để gán
            override fun dispatchKeyEvent(e: KeyEvent): Boolean {
                if (e.keyCode == KeyEvent.KEYCODE_BACK) {
                    if (e.action == KeyEvent.ACTION_UP) closeEditor()
                    return true
                }
                val s = selected ?: return false
                if (e.action == KeyEvent.ACTION_DOWN && s.tag == "key")
                    s.text = KeyEvent.keyCodeToString(e.keyCode).removePrefix("KEYCODE_")
                return true
            }
        }
        root.setBackgroundColor(0x55000000)

        val bar = LinearLayout(this)
        fun tool(t: String, action: () -> Unit) {
            val b = chip(t, 0xEE222222.toInt())
            b.setOnClickListener { action() }
            bar.addView(b, LinearLayout.LayoutParams(-2, -2).apply { marginEnd = 12 })
        }
        tool("+ Phím") { addKey(root, "key", "?", 500f, 300f) }
        tool("+ WASD") { addKey(root, "joy", "W\nA  S  D", 200f, 500f) }
        tool("+ Chuột trái") { addKey(root, "mouse", "LMB", 900f, 400f) }
        tool("+ Tâm ngắm") { addKey(root, "aim", "◎", 800f, 300f) }
        tool("+ Chuột phải") { addKey(root, "mouse", "RMB", 1000f, 250f) }
        tool("+ Nhảy") { addKey(root, "key", "SPACE", 1100f, 550f) }
        fun resize(step: Int) {
            val v = selected ?: return
            val p = v.layoutParams
            p.width = (p.width + step).coerceIn(80, 420)
            p.height = p.width
            v.layoutParams = p
        }
        tool("To +") { resize(20) }
        tool("Nhỏ −") { resize(-20) }
        tool("Xóa nút") {
            selected?.let { root.removeView(it) }
            selected = null
        }
        tool("Lưu & đóng") { closeEditor() }
        val scroll = HorizontalScrollView(this)
        scroll.setPadding(24, 24, 24, 24)
        scroll.addView(bar)
        root.addView(scroll, FrameLayout.LayoutParams(-2, -2, Gravity.TOP or Gravity.CENTER_HORIZONTAL))

        runCatching {
            val a = JSONArray(prefs.getString("keys", "[]"))
            for (i in 0 until a.length()) {
                val o = a.getJSONObject(i)
                addKey(root, o.getString("t"), o.getString("n"),
                    o.getDouble("x").toFloat(), o.getDouble("y").toFloat(), o.optInt("s"))
            }
        }
        wm.addView(root, params(-1, -1, WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN))
        root.isFocusableInTouchMode = true
        root.requestFocus()
        editor = root
    }

    private fun closeEditor() {
        val root = editor ?: return
        val a = JSONArray()
        for (i in 0 until root.childCount) {
            val v = root.getChildAt(i) as? TextView ?: continue
            a.put(JSONObject().put("t", v.tag).put("n", v.text.toString())
                .put("s", v.layoutParams.width).put("x", v.x.toDouble()).put("y", v.y.toDouble()))
        }
        prefs.edit().putString("keys", a.toString()).apply()
        wm.removeView(root)
        editor = null
        selected = null
        showBubble()
    }

    override fun onDestroy() {
        bubble?.let { wm.removeView(it) }
        editor?.let { wm.removeView(it) }
        super.onDestroy()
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
import com.toolmousepcm.permission.ShizukuHelper
import com.toolmousepcm.service.FloatingService
import rikka.shizuku.Shizuku

class MainActivity : AppCompatActivity() {

    private lateinit var swShizuku: SwitchCompat
    private lateinit var swNotify: SwitchCompat
    private lateinit var swOverlay: SwitchCompat
    private var video: VideoView? = null

    private val listener = Shizuku.OnRequestPermissionResultListener { code, _ ->
        if (code == ShizukuHelper.REQ_CODE) refreshStatus()
    }

    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()

    private fun box(color: Int) = GradientDrawable().apply {
        orientation = GradientDrawable.Orientation.LEFT_RIGHT
        colors = intArrayOf(color, 0x44007C91)
        setCornerRadius(dp(18).toFloat())
        setStroke(dp(1), 0xAA00E5FF.toInt())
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

        val permPage = column()
        swShizuku = toggle(permPage, "Quyền Shizuku") {
            if (!ShizukuHelper.isAlive()) toast("Mở app Shizuku và khởi động service trước")
            else if (!ShizukuHelper.hasPermission()) ShizukuHelper.requestPermission()
            refreshStatus()
        }
        swNotify = toggle(permPage, "Quyền thông báo") {
            if (Build.VERSION.SDK_INT >= 33 && !notifyOk())
                requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 2)
            else startActivity(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName))
            refreshStatus()
        }
        swOverlay = toggle(permPage, "Quyền xuất hiện trên cùng") {
            startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:$packageName")))
            refreshStatus()
        }

        val keyPage = column()
        fun action(t: String, run: () -> Unit) = keyPage.addView(Button(this).apply {
            text = t
            setTextColor(Color.WHITE)
            background = box(0x88000000.toInt())
            setOnClickListener { run() }
        }, gap())
        action("Bật trình đặt phím") {
            if (!Settings.canDrawOverlays(this)) toast("Chưa có quyền xuất hiện trên cùng")
            else ContextCompat.startForegroundService(this, Intent(this, FloatingService::class.java))
        }
        action("Tắt trình đặt phím") { stopService(Intent(this, FloatingService::class.java)) }

        val infoPage = column()
        infoPage.addView(label("Thông báo: Người tạo ra app: Hezpor", 16f))

        val pages = listOf(permPage, keyPage, infoPage)
        val names = listOf("🔑 Quyền", "⌨ Đặt phím", "ℹ Thông tin")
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
        menu.addView(label("TOOL MOUSE PRO\nby Hezpor", 14f).apply {
            setShadowLayer(16f, 0f, 0f, 0xFF00E5FF.toInt())
            gravity = Gravity.CENTER
            setPadding(0, dp(6), 0, dp(10))
        })

        val tabs = mutableListOf<TextView>()
        fun show(index: Int) {
            pages.forEachIndexed { n, p -> p.visibility = if (n == index) View.VISIBLE else View.GONE }
            tabs.forEachIndexed { n, t ->
                t.background = box(if (n == index) 0xEE007C91.toInt() else 0x77000000)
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

        runCatching { Shizuku.addRequestPermissionResultListener(listener) }
    }

    override fun onResume() {
        super.onResume()
        video?.start()
        refreshStatus()
    }

    private fun notifyOk() =
        androidx.core.app.NotificationManagerCompat.from(this).areNotificationsEnabled()

    override fun onRequestPermissionsResult(code: Int, p: Array<out String>, r: IntArray) {
        super.onRequestPermissionsResult(code, p, r)
        refreshStatus()
    }

    private fun refreshStatus() {
        swShizuku.isChecked = ShizukuHelper.hasPermission()
        swNotify.isChecked = notifyOk()
        swOverlay.isChecked = Settings.canDrawOverlays(this)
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
