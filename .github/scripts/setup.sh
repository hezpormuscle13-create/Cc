#!/bin/bash
set -euo pipefail

J=app/src/main/java/com/toolmousepcm
R=app/src/main/res
mkdir -p $J/{service,cursor,otg,permission,model,data,macro,ui} $R/{values,xml,raw,drawable-nodpi,drawable}

# ============ GRADLE ============
cat > settings.gradle.kts << 'EOF'
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories { google(); mavenCentral(); maven { url = uri("https://jitpack.io") } }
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
        minSdk = 24; targetSdk = 34
        versionCode = 5; versionName = "5.0"
    }
    buildTypes { release { isMinifyEnabled = false }; debug { isMinifyEnabled = false } }
    compileOptions { sourceCompatibility = JavaVersion.VERSION_17; targetCompatibility = JavaVersion.VERSION_17 }
    kotlinOptions { jvmTarget = "17" }
    packaging { resources.excludes += listOf(
        "META-INF/AL2.0","META-INF/LGPL2.1","META-INF/DEPENDENCIES",
        "META-INF/LICENSE","META-INF/NOTICE","META-INF/*.kotlin_module") }
}
dependencies {
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")
    implementation("dev.rikka.shizuku:api:13.1.5")
    implementation("dev.rikka.shizuku:provider:13.1.5")
}
EOF

cat > app/proguard-rules.pro << 'EOF'
-keep class rikka.shizuku.** { *; }
-keep class moe.shizuku.** { *; }
EOF

# ============ MANIFEST ============
cat > app/src/main/AndroidManifest.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_DATA_SYNC"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.VIBRATE"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>
    <uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>
    <uses-permission android:name="android.permission.QUERY_ALL_PACKAGES"
        tools:ignore="QueryAllPackagesPermission"
        xmlns:tools="http://schemas.android.com/tools"/>
    <uses-feature android:name="android.hardware.usb.host" android:required="false"/>

    <application
        android:name=".App"
        android:allowBackup="true"
        android:label="Tool Mouse Pro"
        android:icon="@drawable/avatar"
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

        <service
            android:name=".service.TouchAccessibility"
            android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE"
            android:exported="true">
            <intent-filter>
                <action android:name="android.accessibilityservice.AccessibilityService"/>
            </intent-filter>
            <meta-data android:name="android.accessibilityservice"
                android:resource="@xml/accessibility_service_config"/>
        </service>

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

        <activity
            android:name=".GameActivity"
            android:screenOrientation="sensorLandscape"
            android:configChanges="orientation|screenSize|screenLayout|smallestScreenSize"
            android:exported="false"/>

        <activity
            android:name=".MacroActivity"
            android:screenOrientation="sensorLandscape"
            android:configChanges="orientation|screenSize|screenLayout|smallestScreenSize"
            android:exported="false"/>
    </application>
</manifest>
EOF

# ============ RES ============
cat > $R/values/strings.xml << 'EOF'
<resources><string name="app_name">Tool Mouse Pro</string></resources>
EOF

cat > $R/xml/file_paths.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<paths><files-path name="files" path="."/></paths>
EOF

cat > $R/xml/accessibility_service_config.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<accessibility-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:accessibilityEventTypes="typeAllMask"
    android:accessibilityFeedbackType="feedbackGeneric"
    android:accessibilityFlags="flagDefault"
    android:canPerformGestures="true"
    android:canRetrieveWindowContent="false"
    android:description="@string/app_name"
    android:notificationTimeout="100"/>
EOF

# ---- Drawables (neon xanh trong suốt) ----
cat > $R/drawable/fox_menu_bg.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient android:angle="135"
        android:startColor="#AA001428" android:centerColor="#AA006B8F" android:endColor="#AA001428"/>
    <corners android:radius="18dp"/>
    <stroke android:width="1dp" android:color="#AA00E5FF"/>
</shape>
EOF

cat > $R/drawable/btn_neon.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient android:angle="0" android:startColor="#AA003D4A" android:endColor="#AA001F2E"/>
    <corners android:radius="10dp"/>
    <stroke android:width="1dp" android:color="#AA00E5FF"/>
</shape>
EOF

# Thanh công cụ dài, trong suốt 40%
cat > $R/drawable/toolbar_bg.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#66000000"/>
    <corners android:radius="22dp"/>
    <stroke android:width="1dp" android:color="#9900E5FF"/>
</shape>
EOF

cat > $R/drawable/toolbar_btn.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#22FFFFFF"/>
    <corners android:radius="16dp"/>
</shape>
EOF

cat > $R/drawable/chip_bg.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#990A2030"/>
    <corners android:radius="16dp"/>
    <stroke android:width="1dp" android:color="#AA00E5FF"/>
</shape>
EOF

cat > $R/drawable/chip_selected.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#CCFF2D75"/>
    <corners android:radius="16dp"/>
    <stroke android:width="2dp" android:color="#FF00E5FF"/>
</shape>
EOF

cat > $R/drawable/fox_btn.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="#CC0A0F1E"/>
    <stroke android:width="2dp" android:color="#FF00E5FF"/>
</shape>
EOF

cat > $R/drawable/gm_panel.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#E60A0F1E"/>
    <corners android:topLeftRadius="14dp" android:bottomRightRadius="14dp"
        android:topRightRadius="3dp" android:bottomLeftRadius="3dp"/>
    <stroke android:width="1dp" android:color="#FF00E5FF"/>
</shape>
EOF

cat > $R/drawable/gm_btn.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#FF131B30"/>
    <corners android:topLeftRadius="8dp" android:bottomRightRadius="8dp"
        android:topRightRadius="2dp" android:bottomLeftRadius="2dp"/>
    <stroke android:width="1dp" android:color="#99FF2D75"/>
</shape>
EOF

# ============ TOÀN MÀN HÌNH ============
cat > $J/Immersive.kt << 'EOF'
package com.toolmousepcm

import android.app.Activity
import android.os.Build
import android.view.WindowManager
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat

fun Activity.immersive() {
    if (Build.VERSION.SDK_INT >= 28) {
        val lp = window.attributes
        lp.layoutInDisplayCutoutMode =
            WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        window.attributes = lp
    }
    WindowCompat.setDecorFitsSystemWindows(window, false)
    WindowInsetsControllerCompat(window, window.decorView).apply {
        systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
        hide(WindowInsetsCompat.Type.systemBars())
    }
}
EOF

# ============ APP ============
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

# ============ SHIZUKU ============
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
        return runCatching { Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED }
            .getOrDefault(false)
    }
    fun requestPermission() {
        if (!isAlive() || Shizuku.isPreV11()) return
        runCatching { Shizuku.requestPermission(REQ_CODE) }
    }
}
EOF

# ============ MODELS ============
cat > $J/model/Game.kt << 'EOF'
package com.toolmousepcm.model

data class Game(val id: String, val name: String, val packageName: String)
EOF

cat > $J/model/KeyConfig.kt << 'EOF'
package com.toolmousepcm.model

import org.json.JSONArray
import org.json.JSONObject

data class KeyConfig(
    var type: String,          // key | joy | mouse | aim | scroll | free | macro | rotate | group
    var name: String,
    var x: Float,
    var y: Float,
    var size: Int = 120,
    var keyCode: Int = -1,
    var macroId: String? = null,
    var groupKeys: List<Int> = emptyList()
) {
    fun toJson() = JSONObject().apply {
        put("t", type); put("n", name); put("x", x.toDouble()); put("y", y.toDouble())
        put("s", size); put("k", keyCode)
        macroId?.let { put("m", it) }
        if (groupKeys.isNotEmpty()) {
            val a = JSONArray(); groupKeys.forEach { a.put(it) }; put("g", a)
        }
    }
    companion object {
        fun fromJson(o: JSONObject) = KeyConfig(
            type = o.optString("t", "key"), name = o.optString("n", "?"),
            x = o.optDouble("x", 0.0).toFloat(), y = o.optDouble("y", 0.0).toFloat(),
            size = o.optInt("s", 120), keyCode = o.optInt("k", -1),
            macroId = o.optString("m").takeIf { it.isNotEmpty() },
            groupKeys = o.optJSONArray("g")?.let { a ->
                (0 until a.length()).map { a.getInt(it) }
            } ?: emptyList()
        )
    }
}
EOF

# ============ DATA ============
cat > $J/data/GameStore.kt << 'EOF'
package com.toolmousepcm.data

import android.content.Context
import com.toolmousepcm.model.Game
import com.toolmousepcm.model.KeyConfig
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

object GameStore {
    private const val PREFS = "games_store"
    private const val KEY = "games"
    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun list(c: Context): List<Game> {
        val arr = JSONArray(prefs(c).getString(KEY, "[]") ?: "[]")
        return (0 until arr.length()).map {
            val o = arr.getJSONObject(it)
            Game(o.getString("id"), o.getString("name"), o.getString("pkg"))
        }
    }
    fun save(c: Context, list: List<Game>) {
        val arr = JSONArray()
        list.forEach { arr.put(JSONObject().put("id", it.id).put("name", it.name).put("pkg", it.packageName)) }
        prefs(c).edit().putString(KEY, arr.toString()).apply()
    }
    fun add(c: Context, name: String, pkg: String): Game {
        val g = Game(UUID.randomUUID().toString(), name, pkg)
        save(c, list(c) + g); return g
    }
    fun remove(c: Context, id: String) { save(c, list(c).filterNot { it.id == id }) }

    fun mapping(c: Context, gameId: String): List<KeyConfig> {
        val raw = c.getSharedPreferences("map_$gameId", Context.MODE_PRIVATE)
            .getString("keys", "[]") ?: "[]"
        val arr = JSONArray(raw)
        return (0 until arr.length()).map { KeyConfig.fromJson(arr.getJSONObject(it)) }
    }
    fun saveMapping(c: Context, gameId: String, keys: List<KeyConfig>) {
        val arr = JSONArray(); keys.forEach { arr.put(it.toJson()) }
        c.getSharedPreferences("map_$gameId", Context.MODE_PRIVATE)
            .edit().putString("keys", arr.toString()).apply()
    }
}
EOF

# ============ MACRO ============
cat > $J/macro/Macro.kt << 'EOF'
package com.toolmousepcm.macro

import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

data class MacroStep(
    val action: String,
    var x1: Int = 0, var y1: Int = 0,
    var x2: Int = 0, var y2: Int = 0,
    var duration: Int = 100
) {
    fun toJson() = JSONObject().apply {
        put("a", action); put("x1", x1); put("y1", y1); put("x2", x2); put("y2", y2); put("d", duration)
    }
    companion object {
        fun fromJson(o: JSONObject) = MacroStep(o.optString("a"), o.optInt("x1"), o.optInt("y1"),
            o.optInt("x2"), o.optInt("y2"), o.optInt("d", 100))
    }
}

data class Macro(
    val id: String = UUID.randomUUID().toString(),
    var name: String = "Macro",
    var steps: MutableList<MacroStep> = mutableListOf(),
    var trigger: String = "press",
    var stopKey: Int = -1,
    var loopDelay: Int = 200
) {
    fun toJson() = JSONObject().apply {
        put("id", id); put("n", name); put("t", trigger); put("k", stopKey); put("l", loopDelay)
        val arr = JSONArray(); steps.forEach { arr.put(it.toJson()) }; put("s", arr)
    }
    companion object {
        fun fromJson(o: JSONObject) = Macro(
            id = o.optString("id", UUID.randomUUID().toString()),
            name = o.optString("n", "Macro"), trigger = o.optString("t", "press"),
            stopKey = o.optInt("k", -1), loopDelay = o.optInt("l", 200),
            steps = o.optJSONArray("s")?.let { a ->
                (0 until a.length()).map { MacroStep.fromJson(a.getJSONObject(it)) }.toMutableList()
            } ?: mutableListOf()
        )
    }
}

object MacroStore {
    private const val PREFS = "macros"; private const val KEY = "list"
    fun list(c: android.content.Context): List<Macro> {
        val arr = JSONArray(c.getSharedPreferences(PREFS, android.content.Context.MODE_PRIVATE)
            .getString(KEY, "[]") ?: "[]")
        return (0 until arr.length()).map { Macro.fromJson(arr.getJSONObject(it)) }
    }
    fun save(c: android.content.Context, list: List<Macro>) {
        val arr = JSONArray(); list.forEach { arr.put(it.toJson()) }
        c.getSharedPreferences(PREFS, android.content.Context.MODE_PRIVATE)
            .edit().putString(KEY, arr.toString()).apply()
    }
    fun addOrUpdate(c: android.content.Context, m: Macro) {
        val all = list(c).toMutableList()
        val i = all.indexOfFirst { it.id == m.id }
        if (i >= 0) all[i] = m else all += m
        save(c, all)
    }
    fun remove(c: android.content.Context, id: String) { save(c, list(c).filterNot { it.id == id }) }
}
EOF

cat > $J/macro/MacroRunner.kt << 'EOF'
package com.toolmousepcm.macro

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.graphics.Path
import android.os.Handler
import android.os.Looper

object MacroRunner {
    private val handler = Handler(Looper.getMainLooper())
    @Volatile private var running = false

    fun run(macro: Macro, svc: AccessibilityService?) {
        if (svc == null) return
        running = true
        step(svc, macro, 0)
    }
    fun stop() { running = false }
    fun isRunning() = running

    private fun step(svc: AccessibilityService, m: Macro, idx: Int) {
        if (!running || idx >= m.steps.size) {
            if (running && m.trigger == "hold" && m.steps.isNotEmpty()) {
                handler.postDelayed({ step(svc, m, 0) }, m.loopDelay.toLong())
            } else running = false
            return
        }
        val s = m.steps[idx]
        when (s.action) {
            "wait" -> handler.postDelayed({ step(svc, m, idx + 1) }, s.duration.toLong())
            "tap" -> {
                val path = Path().apply { moveTo(s.x1.toFloat(), s.y1.toFloat()) }
                svc.dispatchGesture(GestureDescription.Builder()
                    .addStroke(GestureDescription.StrokeDescription(path, 0, s.duration.toLong())).build(),
                    null, null)
                handler.postDelayed({ step(svc, m, idx + 1) }, s.duration.toLong())
            }
            "swipe" -> {
                val path = Path().apply {
                    moveTo(s.x1.toFloat(), s.y1.toFloat()); lineTo(s.x2.toFloat(), s.y2.toFloat())
                }
                svc.dispatchGesture(GestureDescription.Builder()
                    .addStroke(GestureDescription.StrokeDescription(path, 0, s.duration.toLong())).build(),
                    null, null)
                handler.postDelayed({ step(svc, m, idx + 1) }, s.duration.toLong())
            }
            else -> step(svc, m, idx + 1)
        }
    }
}
EOF

# ============ ACCESSIBILITY ============
cat > $J/service/TouchAccessibility.kt << 'EOF'
package com.toolmousepcm.service

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent

class TouchAccessibility : AccessibilityService() {
    override fun onServiceConnected() { super.onServiceConnected(); instance = this }
    override fun onAccessibilityEvent(event: AccessibilityEvent?) {}
    override fun onInterrupt() {}
    override fun onDestroy() { if (instance === this) instance = null; super.onDestroy() }
    companion object { @Volatile var instance: TouchAccessibility? = null }
}
EOF

# ============ CURSOR ============
cat > $J/cursor/CursorOverlay.kt << 'EOF'
package com.toolmousepcm.cursor

import android.content.Context
import android.graphics.*
import android.view.*

class CursorOverlay(private val ctx: Context) {
    private val wm = ctx.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private var view: View? = null
    var size = 48; private set
    var style = 0; private set

    fun show() {
        if (view != null) return
        val v = object : View(ctx) {
            override fun onDraw(canvas: Canvas) {
                val p = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = 0xFF00E5FF.toInt(); style = Paint.Style.STROKE; strokeWidth = 4f
                }
                val r = width / 2f - 4f
                when (style) {
                    0 -> canvas.drawCircle(width / 2f, height / 2f, r, p)
                    1 -> canvas.drawRect(4f, 4f, width - 4f, height - 4f, p)
                    2 -> {
                        canvas.drawCircle(width / 2f, height / 2f, r * 0.6f, p)
                        canvas.drawLine(width / 2f, 4f, width / 2f, height - 4f, p)
                        canvas.drawLine(4f, height / 2f, width - 4f, height / 2f, p)
                    }
                }
            }
        }
        val lp = WindowManager.LayoutParams(size, size,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,
            PixelFormat.TRANSLUCENT).apply { gravity = Gravity.TOP or Gravity.START; x = 300; y = 300 }
        wm.addView(v, lp); view = v
    }
    fun hide() { view?.let { runCatching { wm.removeView(it) } }; view = null }
    fun resize(s: Int) {
        size = s.coerceIn(24, 200)
        view?.let {
            val lp = it.layoutParams as WindowManager.LayoutParams
            lp.width = size; lp.height = size; wm.updateViewLayout(it, lp)
        }
    }
    fun setStyle(s: Int) { style = s; view?.invalidate() }
}
EOF

# ============ INPUT ============
cat > $J/service/InputHelper.kt << 'EOF'
package com.toolmousepcm.service

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.graphics.Path
import android.os.Handler
import android.os.Looper
import com.toolmousepcm.macro.Macro
import com.toolmousepcm.macro.MacroRunner

object InputHelper {
    private val handler = Handler(Looper.getMainLooper())

    fun tap(x: Float, y: Float, duration: Long = 40) {
        val svc = TouchAccessibility.instance ?: return
        val path = Path().apply { moveTo(x, y) }
        svc.dispatchGesture(GestureDescription.Builder()
            .addStroke(GestureDescription.StrokeDescription(path, 0, duration)).build(), null, null)
    }
    fun swipe(x1: Float, y1: Float, x2: Float, y2: Float, duration: Long = 200) {
        val svc = TouchAccessibility.instance ?: return
        val path = Path().apply { moveTo(x1, y1); lineTo(x2, y2) }
        svc.dispatchGesture(GestureDescription.Builder()
            .addStroke(GestureDescription.StrokeDescription(path, 0, duration)).build(), null, null)
    }
    fun joystick(cx: Float, cy: Float, dx: Float, dy: Float, duration: Long = 120, onEnd: (() -> Unit)? = null) {
        val svc = TouchAccessibility.instance ?: return
        val path = Path().apply { moveTo(cx, cy); lineTo(cx + dx, cy + dy) }
        svc.dispatchGesture(GestureDescription.Builder()
            .addStroke(GestureDescription.StrokeDescription(path, 0, duration)).build(),
            object : AccessibilityService.GestureResultCallback() {
                override fun onCompleted(g: GestureDescription?) { onEnd?.invoke() }
                override fun onCancelled(g: GestureDescription?) { onEnd?.invoke() }
            }, handler)
    }
    fun runMacro(m: Macro) = MacroRunner.run(m, TouchAccessibility.instance)
    fun stopMacro() = MacroRunner.stop()
}
EOF

# ============ FLOATING SERVICE (THANH CÔNG CỤ NHỎ GỌN) ============
cat > $J/service/FloatingService.kt << 'EOF'
package com.toolmousepcm.service

import android.app.Service
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.IBinder
import android.view.*
import android.widget.*
import androidx.core.app.NotificationCompat
import com.toolmousepcm.R
import com.toolmousepcm.cursor.CursorOverlay
import com.toolmousepcm.data.GameStore
import com.toolmousepcm.macro.MacroStore
import com.toolmousepcm.model.KeyConfig
import kotlin.math.abs


class FloatingService : Service() {
    private lateinit var wm: WindowManager
    private var toolbar: LinearLayout? = null
    private var mappingRoot: FrameLayout? = null
    private var mousePanel: FrameLayout? = null
    private var cursorVisible = true
    private var selected: TextView? = null
    private var gameId: String = "default"
    private var mouseSensitivity = 1f
    private var pollingMs = 8L
    private lateinit var cursor: CursorOverlay
    private var expanded = false

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
        startForeground(1, NotificationCompat.Builder(this, "tpc")
            .setContentTitle("Tool Mouse Pro").setContentText("Đang chạy • Hezpor")
            .setSmallIcon(android.R.drawable.ic_menu_edit).build())
        cursor = CursorOverlay(this); cursor.show()
        showToolbar()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        intent?.getStringExtra("gameId")?.let { gameId = it }
        return START_STICKY
    }

    // ============ NÚT CÁO + THANH CÔNG CỤ ============
    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()

    private fun gmButton(t: String, action: () -> Unit) = TextView(this).apply {
        text = t; textSize = 11f; setTextColor(Color.WHITE); gravity = Gravity.CENTER
        typeface = android.graphics.Typeface.DEFAULT_BOLD
        minWidth = dp(34); setPadding(dp(8), dp(7), dp(8), dp(7))
        background = getDrawable(R.drawable.gm_btn)
        setOnClickListener { action() }
    }

    private fun showToolbar() {
        if (toolbar != null) return
        val bar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        val menu = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            background = getDrawable(R.drawable.gm_panel)
            setPadding(dp(5), dp(4), dp(5), dp(4))
            visibility = View.GONE
        }
        fun item(t: String, action: () -> Unit) {
            menu.addView(gmButton(t, action),
                LinearLayout.LayoutParams(-2, -2).apply { marginEnd = dp(4) })
        }
        item("⌨ PHÍM") { toggleMapping() }
        item("🖱 CHUỘT") { if (mousePanel != null) removePanel() else showMousePanel() }
        item("■ DỪNG") {
            InputHelper.stopMacro()
            Toast.makeText(this, "Đã dừng macro", Toast.LENGTH_SHORT).show()
        }
        item("👁") {
            cursorVisible = !cursorVisible
            if (cursorVisible) cursor.show() else cursor.hide()
        }

        val fox = ImageView(this).apply {
            setImageResource(R.drawable.fox)
            background = this@FloatingService.getDrawable(R.drawable.fox_btn)
            setPadding(dp(4), dp(4), dp(4), dp(4))
        }
        bar.addView(fox, LinearLayout.LayoutParams(dp(46), dp(46)).apply { marginEnd = dp(6) })
        bar.addView(menu)

        val lp = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT, WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE, PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.TOP or Gravity.START; x = 40; y = 40 }

        drag(fox, { lp.x.toFloat() to lp.y.toFloat() },
            { x, y -> lp.x = x.toInt(); lp.y = y.toInt(); wm.updateViewLayout(bar, lp) }) {
            expanded = !expanded
            menu.visibility = if (expanded) View.VISIBLE else View.GONE
            if (!expanded) { closeEditor(); removePanel() }
        }
        wm.addView(bar, lp)
        toolbar = bar
    }

    // đưa nút cáo lên trên cùng sau khi mở lớp phủ khác
    private fun raiseToolbar() {
        val bar = toolbar ?: return
        val lp = bar.layoutParams
        wm.removeViewImmediate(bar)
        wm.addView(bar, lp)
    }

    private fun drag(v: View, pos: () -> Pair<Float, Float>,
                     move: (Float, Float) -> Unit, tap: () -> Unit) {
        var dx = 0f; var dy = 0f; var sx = 0f; var sy = 0f; var moved = false
        v.setOnTouchListener { _, e ->
            when (e.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    val p = pos(); sx = e.rawX; sy = e.rawY
                    dx = p.first - sx; dy = p.second - sy; moved = false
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

    // ============ BẢNG CHUỘT ============
    private fun showMousePanel() {
        val panel = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = getDrawable(R.drawable.gm_panel)
            setPadding(dp(12), dp(8), dp(12), dp(8))
        }
        fun row(t: String, min: Int, max: Int, v: Int, onChange: (Int) -> Unit) {
            val label = TextView(this).apply {
                text = "$t: $v"; setTextColor(Color.WHITE); textSize = 11f
            }
            val seek = SeekBar(this).apply {
                this.max = max - min; progress = v - min
                setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
                    override fun onProgressChanged(s: SeekBar, p: Int, u: Boolean) {
                        label.text = "$t: ${p + min}"; onChange(p + min)
                    }
                    override fun onStartTrackingTouch(s: SeekBar) {}
                    override fun onStopTrackingTouch(s: SeekBar) {}
                })
            }
            panel.addView(label); panel.addView(seek)
        }
        row("Độ nhạy (x10)", 2, 30, (mouseSensitivity * 10).toInt()) { mouseSensitivity = it / 10f }
        row("Cỡ con trỏ", 24, 160, cursor.size) { cursor.resize(it) }
        row("Kiểu con trỏ (0-2)", 0, 2, cursor.style) { cursor.setStyle(it) }
        row("Polling (ms)", 1, 16, pollingMs.toInt()) { pollingMs = it.toLong() }

        panel.addView(gmButton("✕ ĐÓNG") { removePanel() })

        val c = FrameLayout(this).apply { addView(panel) }
        val lp = WindowManager.LayoutParams(
            dp(240),
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE, PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.CENTER }
        closeEditor(); removePanel()
        wm.addView(c, lp); mousePanel = c; raiseToolbar()
    }

    private fun removePanel() {
        mousePanel?.let { runCatching { wm.removeView(it) } }
        mousePanel = null
    }

    // ============ TRÌNH ĐẶT PHÍM ============
    private fun toggleMapping() {
        if (mappingRoot != null) { closeEditor(); return }
        removePanel(); openEditor()
    }

    private fun column() = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }

    private fun chipView(k: KeyConfig): TextView = TextView(this).apply {
        text = k.name; textSize = 12f; gravity = Gravity.CENTER
        setTextColor(Color.WHITE)
        background = getDrawable(R.drawable.chip_bg)
        setPadding(8, 8, 8, 8); tag = k
    }

    private fun openEditor() {
        val root = object : FrameLayout(this) {
            override fun dispatchKeyEvent(e: KeyEvent): Boolean {
                if (e.keyCode == KeyEvent.KEYCODE_BACK && e.action == KeyEvent.ACTION_UP) {
                    closeEditor(); return true
                }
                val s = selected ?: return false
                val k = s.tag as? KeyConfig ?: return false
                if (e.action == KeyEvent.ACTION_DOWN && k.type == "key") {
                    k.keyCode = e.keyCode
                    s.text = KeyEvent.keyCodeToString(e.keyCode).removePrefix("KEYCODE_")
                    k.name = s.text.toString()
                }
                return true
            }
        }
        root.setBackgroundColor(0x22000000)

        // BẢNG MAP PHÍM theo từng menu
        val panel = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = getDrawable(R.drawable.gm_panel)
            setPadding(dp(8), dp(6), dp(8), dp(8))
        }
        val body = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        fun cell() = LinearLayout.LayoutParams(0, -2, 1f).apply { setMargins(dp(2), dp(2), dp(2), dp(2)) }
        fun line(parent: LinearLayout, vararg buttons: View) {
            val r = LinearLayout(this)
            buttons.forEach { r.addView(it, cell()) }
            parent.addView(r, LinearLayout.LayoutParams(-1, -2))
        }
        fun key(label: String, type: String, name: String, x: Float, y: Float, size: Int = 110) =
            gmButton(label) { addKey(root, KeyConfig(type, name, x, y, size)) }.apply { minHeight = dp(40) }

        val pages = listOf(column(), column(), column())
        line(pages[0], key("⌨\nPhím", "key", "?", 500f, 300f), key("⤒\nNhảy", "key", "SPC", 1100f, 550f))
        line(pages[0], key("★\nMacro", "macro", "M1", 350f, 550f), key("▦\nNhóm", "group", "G", 500f, 550f))
        line(pages[1], key("✥\nWASD", "joy", "WASD", 200f, 500f, 240), key("👀\nFree", "free", "FREE", 350f, 400f))
        line(pages[1], key("↻\nXoay", "rotate", "360°", 400f, 250f), key("⇅\nCuộn", "scroll", "⇅", 1200f, 400f))
        line(pages[2], key("◧\nLMB", "mouse", "LMB", 900f, 400f), key("◨\nRMB", "mouse", "RMB", 1000f, 250f))
        line(pages[2], key("◎\nNgắm", "aim", "◎", 800f, 300f))

        val tabs = mutableListOf<TextView>()
        fun showPage(index: Int) {
            pages.forEachIndexed { n, p -> p.visibility = if (n == index) View.VISIBLE else View.GONE }
            tabs.forEachIndexed { n, t -> t.setTextColor(if (n == index) 0xFF00E5FF.toInt() else 0x88FFFFFF.toInt()) }
        }
        listOf("PHÍM", "DI CHUYỂN", "BẮN").forEachIndexed { n, t -> tabs.add(gmButton(t) { showPage(n) }) }

        val title = TextView(this).apply {
            text = "◆ MAP PHÍM"; textSize = 13f; setTextColor(0xFF00E5FF.toInt())
            typeface = android.graphics.Typeface.DEFAULT_BOLD
        }
        val header = LinearLayout(this).apply { gravity = Gravity.CENTER_VERTICAL }
        header.addView(title, LinearLayout.LayoutParams(0, -2, 1f))
        header.addView(gmButton("▁") {
            body.visibility = if (body.visibility == View.VISIBLE) View.GONE else View.VISIBLE
        })
        panel.addView(header, LinearLayout.LayoutParams(-1, -2))

        line(body, *tabs.toTypedArray())
        pages.forEach { body.addView(it, LinearLayout.LayoutParams(-1, -2)) }
        line(body,
            gmButton("➖") { sizeStep(-20) },
            gmButton("➕") { sizeStep(20) },
            gmButton("🗑") { selected?.let { root.removeView(it) }; selected = null },
            gmButton("💾 LƯU") { closeEditor() })
        panel.addView(body, LinearLayout.LayoutParams(-1, -2))
        showPage(0)

        root.addView(panel, FrameLayout.LayoutParams(dp(240), -2,
            Gravity.END or Gravity.CENTER_VERTICAL).apply { marginEnd = dp(12) })
        // giữ tiêu đề để kéo bảng đi chỗ khác
        drag(title, { panel.x to panel.y }, { nx, ny -> panel.x = nx; panel.y = ny }, {})

        GameStore.mapping(this, gameId).forEach { addKey(root, it) }

        wm.addView(root, WindowManager.LayoutParams(
            -2, -2, WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN, PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.TOP or Gravity.START; width = -1; height = -1 })
        mappingRoot = root
        raiseToolbar()
    }

    private fun addKey(root: FrameLayout, k: KeyConfig) {
        val v = chipView(k)
        v.layoutParams = FrameLayout.LayoutParams(k.size, k.size)
        v.x = k.x; v.y = k.y
        root.addView(v)
        drag(v, { v.x to v.y }, { nx, ny -> v.x = nx; v.y = ny; k.x = nx; k.y = ny }) {
            (selected?.tag as? KeyConfig)?.let { selected?.background = getDrawable(R.drawable.chip_bg) }
            selected = v; v.background = getDrawable(R.drawable.chip_selected)
        }
        v.setOnClickListener {
            when (k.type) {
                "key", "mouse", "aim" ->
                    InputHelper.tap(v.x + v.width / 2f, v.y + v.height / 2f)
                "scroll" -> InputHelper.swipe(
                    v.x + v.width / 2f, v.y + v.height / 2f,
                    v.x + v.width / 2f, v.y + v.height / 2f - 100, 120)
                "rotate" -> {
                    val cx = v.x + v.width / 2f; val cy = v.y + v.height / 2f
                    InputHelper.swipe(cx + 80f, cy, cx, cy + 80f, 200)
                }
                "joystick" -> InputHelper.joystick(
                    v.x + v.width / 2f, v.y + v.height / 2f, 40f, 0f, 100)
                "macro" -> MacroStore.list(this).firstOrNull { it.id == k.macroId }
                    ?.let { InputHelper.runMacro(it) }
            }
        }
    }

    private fun sizeStep(step: Int) {
        val v = selected ?: return
        val k = v.tag as? KeyConfig ?: return
        k.size = (k.size + step).coerceIn(80, 400)
        val p = v.layoutParams; p.width = k.size; p.height = k.size; v.layoutParams = p
    }

    private fun closeEditor() {
        val root = mappingRoot ?: return
        val keys = mutableListOf<KeyConfig>()
        for (i in 0 until root.childCount) {
            val v = root.getChildAt(i) as? TextView ?: continue
            val k = v.tag as? KeyConfig ?: continue
            k.x = v.x; k.y = v.y; k.size = v.layoutParams.width; keys += k
        }
        GameStore.saveMapping(this, gameId, keys)
        runCatching { wm.removeView(root) }
        mappingRoot = null; selected = null
    }

    override fun onDestroy() {
        toolbar?.let { runCatching { wm.removeView(it) } }
        mappingRoot?.let { runCatching { wm.removeView(it) } }
        removePanel(); cursor.hide(); super.onDestroy()
    }
}
EOF

# ============ GAME ACTIVITY (CÁO 9 ĐUÔI) ============
cat > $J/GameActivity.kt << 'EOF'
package com.toolmousepcm

import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.widget.*
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import com.toolmousepcm.cursor.CursorOverlay
import com.toolmousepcm.model.Game
import com.toolmousepcm.service.FloatingService

class GameActivity : AppCompatActivity() {
    private lateinit var game: Game
    private lateinit var overlay: CursorOverlay
    private var cursorStyle = 0
    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()

    private fun neonBtn(t: String, action: () -> Unit) = Button(this).apply {
        text = t; setTextColor(Color.WHITE); textSize = 12f
        minHeight = 0; minimumHeight = 0; stateListAnimator = null
        background = ContextCompat.getDrawable(this@GameActivity, R.drawable.gm_btn)
        layoutParams = LinearLayout.LayoutParams(-1, dp(36)).apply { bottomMargin = dp(5) }
        setOnClickListener { action() }
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) immersive()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        game = Game(intent.getStringExtra("id") ?: "",
            intent.getStringExtra("name") ?: "Game",
            intent.getStringExtra("pkg") ?: "")

        val bg = object : View(this) {
            override fun onDraw(canvas: android.graphics.Canvas) {
                val p = android.graphics.Paint().apply {
                    shader = android.graphics.LinearGradient(0f, 0f, width.toFloat(), height.toFloat(),
                        intArrayOf(0xFF001428.toInt(), 0xFF006B8F.toInt(), 0xFF001428.toInt()),
                        null, android.graphics.Shader.TileMode.CLAMP)
                }
                canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), p)
            }
        }
        val root = FrameLayout(this)
        root.addView(bg, FrameLayout.LayoutParams(-1, -1))

        // Cáo 9 đuôi
        val foxId = resources.getIdentifier("avatar", "drawable", packageName)
        root.addView(ImageView(this).apply {
            if (foxId != 0) setImageResource(foxId)
            scaleType = ImageView.ScaleType.CENTER_CROP
        }, FrameLayout.LayoutParams(dp(180), dp(180)).apply {
            gravity = Gravity.START or Gravity.CENTER_VERTICAL; marginStart = dp(60)
        })

        root.addView(TextView(this).apply {
            text = "🦊 ${game.name}\nTOOL MOUSE PRO"
            textSize = 14f; setTextColor(Color.WHITE); gravity = Gravity.CENTER
            setShadowLayer(20f, 0f, 0f, 0xFF00E5FF.toInt())
        }, FrameLayout.LayoutParams(dp(180), -2).apply {
            gravity = Gravity.START or Gravity.BOTTOM; marginStart = dp(60); bottomMargin = dp(16)
        })

        val panel = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = ContextCompat.getDrawable(this@GameActivity, R.drawable.gm_panel)
            setPadding(dp(10), dp(10), dp(10), dp(5))
        }
        panel.addView(neonBtn("▶ CHƠI / TIẾP TỤC") {
            val i = Intent(this, FloatingService::class.java).putExtra("gameId", game.id)
            ContextCompat.startForegroundService(this, i)
            if (game.packageName.isNotBlank())
                packageManager.getLaunchIntentForPackage(game.packageName)?.let { startActivity(it) }
            finish()
        })
        panel.addView(neonBtn("⌨ Gán phím") {
            ContextCompat.startForegroundService(this,
                Intent(this, FloatingService::class.java).putExtra("gameId", game.id))
        })
        panel.addView(neonBtn("🎯 Quản lý Macro") {
            startActivity(Intent(this, MacroActivity::class.java))
        })
        panel.addView(neonBtn("🖱 Cài chuột") {
            Toast.makeText(this, "Bấm nút cáo rồi chọn 🖱 CHUỘT", Toast.LENGTH_LONG).show()
        })
        panel.addView(neonBtn("⟲ Đổi kiểu con trỏ") {
            cursorStyle = (cursorStyle + 1) % 3; overlay.setStyle(cursorStyle)
        })
        panel.addView(neonBtn("← Quay lại") { finish() })

        root.addView(ScrollView(this).apply { addView(panel) },
            FrameLayout.LayoutParams(dp(220), -2).apply {
                gravity = Gravity.END or Gravity.CENTER_VERTICAL; marginEnd = dp(40)
            })

        setContentView(root)
        overlay = CursorOverlay(this); overlay.show()
    }
    override fun onDestroy() { overlay.hide(); super.onDestroy() }
}
EOF

# ============ MACRO ACTIVITY ============
cat > $J/MacroActivity.kt << 'EOF'
package com.toolmousepcm

import android.graphics.Color
import android.os.Bundle
import android.view.Gravity
import android.widget.*
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import com.toolmousepcm.macro.Macro
import com.toolmousepcm.macro.MacroStep
import com.toolmousepcm.macro.MacroStore

class MacroActivity : AppCompatActivity() {
    private lateinit var listBox: LinearLayout
    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()

    private fun btn(t: String, action: () -> Unit) = TextView(this).apply {
        text = t; setTextColor(Color.WHITE); textSize = 12f; gravity = Gravity.CENTER
        minWidth = dp(40); setPadding(dp(12), dp(8), dp(12), dp(8))
        background = ContextCompat.getDrawable(this@MacroActivity, R.drawable.gm_btn)
        setOnClickListener { action() }
    }

    private fun side() = LinearLayout.LayoutParams(-2, -2).apply { marginStart = dp(6) }

    private fun title(t: String, size: Float) = TextView(this).apply {
        text = t; textSize = size; setTextColor(Color.WHITE)
        typeface = android.graphics.Typeface.DEFAULT_BOLD
        layoutParams = LinearLayout.LayoutParams(0, -2, 1f)
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) immersive()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val panel = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = ContextCompat.getDrawable(this@MacroActivity, R.drawable.gm_panel)
            setPadding(dp(12), dp(10), dp(12), dp(10))
        }
        val header = LinearLayout(this).apply { gravity = Gravity.CENTER_VERTICAL }
        header.addView(title("🎯 MACRO", 15f))
        header.addView(btn("＋ TẠO") {
            MacroStore.addOrUpdate(this, Macro(name = "Macro ${MacroStore.list(this).size + 1}",
                steps = mutableListOf(MacroStep("tap", 500, 500, 500, 500, 100),
                    MacroStep("wait", duration = 200))))
            refresh()
        }, side())
        header.addView(btn("✕") { finish() }, side())
        panel.addView(header, LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = dp(8) })
        listBox = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        panel.addView(ScrollView(this).apply { addView(listBox) })

        val root = FrameLayout(this).apply { setBackgroundColor(0xFF050914.toInt()) }
        root.addView(panel, FrameLayout.LayoutParams(dp(400), -2, Gravity.CENTER).apply {
            topMargin = dp(16); bottomMargin = dp(16)
        })
        setContentView(root); refresh()
    }

    private fun refresh() {
        listBox.removeAllViews()
        MacroStore.list(this).forEach { m ->
            val row = LinearLayout(this).apply { gravity = Gravity.CENTER_VERTICAL }
            row.addView(title("${m.name}  •  ${m.steps.size} bước  •  ${m.trigger}", 12f))
            row.addView(btn("▶") { com.toolmousepcm.macro.MacroRunner.run(
                m, com.toolmousepcm.service.TouchAccessibility.instance) }, side())
            row.addView(btn("■") { com.toolmousepcm.macro.MacroRunner.stop() }, side())
            row.addView(btn("🗑") { MacroStore.remove(this, m.id); refresh() }, side())
            listBox.addView(row, LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = dp(6) })
        }
    }
}
EOF

# ============ MAIN ACTIVITY (CHỌN GAME TỪ DANH SÁCH APP) ============
cat > $J/MainActivity.kt << 'EOF'
package com.toolmousepcm

import android.content.Intent
import android.content.pm.PackageManager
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
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.appcompat.widget.SwitchCompat
import androidx.core.content.ContextCompat
import com.toolmousepcm.data.GameStore
import com.toolmousepcm.model.Game
import com.toolmousepcm.permission.ShizukuHelper
import rikka.shizuku.Shizuku

class MainActivity : AppCompatActivity() {

    private lateinit var swShizuku: SwitchCompat
    private lateinit var swNotify: SwitchCompat
    private lateinit var swOverlay: SwitchCompat
    private lateinit var gameList: LinearLayout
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
        text = t; textSize = size; setTextColor(Color.WHITE)
    }

    private fun gap() = LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = dp(8) }
    private fun column() = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }

    private fun toggle(parent: LinearLayout, t: String, action: (Boolean) -> Unit): SwitchCompat {
        val s = SwitchCompat(this).apply {
            text = t; textSize = 15f; setTextColor(Color.WHITE)
            background = box(0x88000000.toInt())
            setPadding(dp(16), dp(14), dp(16), dp(14))
        }
        s.setOnClickListener { action(s.isChecked) }
        parent.addView(s, gap())
        return s
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) immersive()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Trang 1: Quyền
        val permPage = column()
        swShizuku = toggle(permPage, "Quyền Shizuku") {
            if (!ShizukuHelper.isAlive()) toast("Mở Shizuku và khởi động service trước")
            else if (!ShizukuHelper.hasPermission()) ShizukuHelper.requestPermission()
            refreshStatus()
        }
        swNotify = toggle(permPage, "Quyền thông báo") {
            if (Build.VERSION.SDK_INT >= 33 && !notifyOk())
                requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 2)
            refreshStatus()
        }
        swOverlay = toggle(permPage, "Quyền xuất hiện trên cùng") {
            startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:$packageName")))
            refreshStatus()
        }
        permPage.addView(Button(this).apply {
            text = "⚙ Bật dịch vụ trợ năng (bắt buộc cho Macro/chạm)"
            setTextColor(Color.WHITE)
            background = box(0x88000000.toInt())
            setOnClickListener { startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)) }
        }, gap())

        // Trang 2: Game của tôi
        val gamePage = column()
        gamePage.addView(Button(this).apply {
            text = "➕ THÊM GAME (chọn từ app đã cài)"
            setTextColor(Color.WHITE); textSize = 15f
            background = box(0xEE007C91.toInt())
            setOnClickListener { pickApp() }
        }, gap())
        gameList = column()
        gamePage.addView(gameList)

        // Trang 3: Thông tin
        val infoPage = column()
        infoPage.addView(label("🦊 TOOL MOUSE PRO\nNgười tạo: Hezpor\n\n" +
            "• Mapping phím chuột → chạm/vuốt Android\n" +
            "• Kết nối Bluetooth / USB / OTG / Shizuku\n" +
            "• Macro đa bước, xoay 360°, free look, cuộn\n" +
            "• Polling rate, độ nhạy, kiểu con trỏ", 15f))

        val pages = listOf(permPage, gamePage, infoPage)
        val names = listOf("🔑 Quyền", "🎮 Game", "ℹ Thông tin")
        val content = FrameLayout(this)
        pages.forEach { content.addView(it) }

        val menu = column().apply { setPadding(0, 0, dp(12), 0) }
        val avatarId = resources.getIdentifier("avatar", "drawable", packageName)
        if (avatarId != 0) menu.addView(ImageView(this).apply {
            setImageResource(avatarId)
            scaleType = ImageView.ScaleType.CENTER_CROP
            background = box(Color.WHITE); clipToOutline = true
        }, LinearLayout.LayoutParams(dp(72), dp(72)).apply { gravity = Gravity.CENTER_HORIZONTAL })
        menu.addView(label("TOOL MOUSE PRO\nby Hezpor", 14f).apply {
            setShadowLayer(16f, 0f, 0f, 0xFF00E5FF.toInt())
            gravity = Gravity.CENTER; setPadding(0, dp(6), 0, dp(10))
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
            tabs.add(tab); menu.addView(tab, gap())
        }
        show(0)

        val panel = LinearLayout(this).apply {
            setPadding(dp(40), dp(16), dp(40), dp(16))
            setBackgroundColor(0x33000000)
        }
        panel.addView(ScrollView(this).apply { addView(menu) },
            LinearLayout.LayoutParams(dp(170), -1))
        panel.addView(ScrollView(this).apply { addView(content) },
            LinearLayout.LayoutParams(0, -1, 1f))

        val root = FrameLayout(this)
        root.setBackgroundColor(Color.BLACK)
        video = setupVideo(root)
        root.addView(panel)
        setContentView(root)

        runCatching { Shizuku.addRequestPermissionResultListener(listener) }
        refreshGames()
    }

    // ============ VIDEO FULL MÀN HÌNH KHÔNG LÒI VIỀN ============
    private fun setupVideo(root: FrameLayout): VideoView? {
        val bgId = resources.getIdentifier("bg", "raw", packageName)
        if (bgId == 0) return null
        val vv = VideoView(this)
        if (Build.VERSION.SDK_INT >= 26) vv.setAudioFocusRequest(AudioManager.AUDIOFOCUS_NONE)
        vv.setOnPreparedListener { mp ->
            mp.isLooping = true
            mp.setVolume(0f, 0f)
            val vw = mp.videoWidth.coerceAtLeast(1)
            val vh = mp.videoHeight.coerceAtLeast(1)
            fun cover() {
                if (root.width == 0 || root.height == 0) return
                val k = maxOf(root.width.toFloat() / vw, root.height.toFloat() / vh)
                val w = kotlin.math.ceil(vw * k).toInt()
                val h = kotlin.math.ceil(vh * k).toInt()
                if (vv.layoutParams.width != w || vv.layoutParams.height != h)
                    vv.layoutParams = FrameLayout.LayoutParams(w, h, Gravity.CENTER)
            }
            root.post { cover() }
            root.addOnLayoutChangeListener { _, _, _, _, _, _, _, _, _ -> root.post { cover() } }
            vv.start()
        }
        vv.setVideoURI(Uri.parse("android.resource://$packageName/$bgId"))
        root.addView(vv, FrameLayout.LayoutParams(-1, -1, Gravity.CENTER))
        return vv
    }

    // ============ CHỌN GAME TỪ APP ĐÃ CÀI ============
    private fun pickApp() {
        val pm = packageManager
        val intent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }
        val apps = pm.queryIntentActivities(intent, 0)
            .sortedBy { it.loadLabel(pm).toString().lowercase() }
        if (apps.isEmpty()) { toast("Không tìm thấy app nào"); return }

        val names = apps.map { it.loadLabel(pm).toString() }.toTypedArray()
        val pkgs = apps.map { it.activityInfo.packageName }

        AlertDialog.Builder(this)
            .setTitle("Chọn game")
            .setItems(names) { _, pos ->
                if (GameStore.list(this).any { it.packageName == pkgs[pos] }) {
                    toast("Game này đã có trong danh sách")
                } else {
                    GameStore.add(this, names[pos], pkgs[pos])
                    refreshGames(); toast("Đã thêm: ${names[pos]}")
                }
            }
            .setNegativeButton("Đóng", null)
            .show()
    }

    private fun refreshGames() {
        gameList.removeAllViews()
        val list = GameStore.list(this)
        if (list.isEmpty()) {
            gameList.addView(label("Chưa có game nào. Nhấn ➕ THÊM GAME để chọn 👆", 13f).apply {
                setPadding(0, dp(12), 0, 0); setTextColor(0x88FFFFFF.toInt())
            })
            return
        }
        list.forEach { g ->
            val row = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                background = box(0x88000000.toInt())
                setPadding(dp(12), dp(10), dp(12), dp(10))
            }
            row.addView(label(g.name, 15f), LinearLayout.LayoutParams(0, -2, 1f))
            row.addView(Button(this).apply {
                text = "▶ CHƠI"; textSize = 13f; setTextColor(Color.WHITE)
                background = box(0xEE007C91.toInt())
                setOnClickListener { launchGame(g) }
            }, LinearLayout.LayoutParams(-2, -2).apply { marginEnd = dp(6) })
            row.addView(Button(this).apply {
                text = "🗑"; textSize = 13f; setTextColor(Color.WHITE)
                background = box(0xEEAA2233.toInt())
                setOnClickListener { GameStore.remove(this@MainActivity, g.id); refreshGames() }
            }, LinearLayout.LayoutParams(-2, -2))
            gameList.addView(row, gap())
        }
    }

    private fun launchGame(g: Game) {
        if (!Settings.canDrawOverlays(this)) {
            toast("Hãy bật quyền xuất hiện trên cùng trước"); return
        }
        startActivity(Intent(this, GameActivity::class.java).apply {
            putExtra("id", g.id); putExtra("name", g.name); putExtra("pkg", g.packageName)
        })
    }

    override fun onResume() {
        super.onResume()
        video?.start()
        refreshStatus()
    }

    private fun notifyOk() =
        androidx.core.app.NotificationManagerCompat.from(this).areNotificationsEnabled()

    override fun onRequestPermissionsResult(code: Int, p: Array<out String>, r: IntArray) {
        super.onRequestPermissionsResult(code, p, r); refreshStatus()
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

# ============ TÀI NGUYÊN ============
VID=$(find . -path ./app -prune -o -path ./.git -prune -o -type f -iname '*.mp4' -print | sort | head -n 1)
IMG=$(find . -path ./app -prune -o -path ./.git -prune -o -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \) -print | sort | head -n 1)

if [ -z "$VID" ] || [ -z "$IMG" ]; then
  echo "::error::Thiếu file. Video: ${VID:-CHUA CO} | Ảnh: ${IMG:-CHUA CO}. Upload lên repo rồi Commit."
  exit 1
fi

echo "Video: $VID | Ảnh: $IMG"
cp "$VID" $R/raw/bg.mp4
if head -c 4 "$IMG" | grep -q PNG; then EXT=png; else EXT=jpg; fi
rm -f $R/drawable-nodpi/avatar.*
cp "$IMG" $R/drawable-nodpi/avatar.$EXT

# ---- ảnh cáo cho nút menu nổi ----
base64 -d > $R/drawable-nodpi/fox.webp << 'EOF'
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
lWho/SefPHpKfUycykrpF3wQfRtcUrkAAAAAAA==
EOF

echo "✅ Xong v5!"
