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
        versionCode = 3; versionName = "3.0"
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
    private var selected: TextView? = null
    private var gameId: String = "default"
    private var mouseSensitivity = 1f
    private var pollingMs = 8L
    private lateinit var cursor: CursorOverlay
    private var collapsed = false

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

    // ============ THANH CÔNG CỤ DẢI DÀI, NHỎ, TRONG SUỐT ============
    private fun showToolbar() {
        if (toolbar != null) return
        val bar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            background = getDrawable(R.drawable.toolbar_bg)
            setPadding(6, 4, 6, 4)
            alpha = 0.85f
        }
        fun icon(t: String, action: () -> Unit) = TextView(this).apply {
            text = t; textSize = 15f; setTextColor(Color.WHITE)
            setPadding(14, 6, 14, 6)
            background = getDrawable(R.drawable.toolbar_btn)
            setOnClickListener { action() }
        }
        bar.addView(icon("⛶") { toggleCollapse() })
        bar.addView(icon("⌨") { toggleMapping() })
        bar.addView(icon("🖱") { showMousePanel() })
        bar.addView(icon("🎯") { InputHelper.stopMacro()
            Toast.makeText(this, "Đã dừng macro", Toast.LENGTH_SHORT).show() })
        bar.addView(icon("👁") { cursor.hide() })

        val lp = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT, WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE, PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.TOP or Gravity.START; x = 40; y = 40 }

        drag(bar, { lp.x.toFloat() to lp.y.toFloat() },
            { x, y -> lp.x = x.toInt(); lp.y = y.toInt(); wm.updateViewLayout(bar, lp) }, {})
        wm.addView(bar, lp)
        toolbar = bar
    }

    private fun toggleCollapse() {
        collapsed = !collapsed
        val bar = toolbar ?: return
        if (collapsed) bar.visibility = View.GONE
        else bar.visibility = View.VISIBLE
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
            background = getDrawable(R.drawable.fox_menu_bg)
            setPadding(40, 30, 40, 30)
        }
        fun row(t: String, min: Int, max: Int, v: Int, onChange: (Int) -> Unit) {
            val label = TextView(this).apply {
                text = "$t: $v"; setTextColor(Color.WHITE); textSize = 13f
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

        panel.addView(TextView(this).apply {
            text = "🔗 Bluetooth / USB / OTG / Shizuku"
            setTextColor(0xCCCCCCCC.toInt()); textSize = 12f; setPadding(0, 12, 0, 12)
        })
        panel.addView(TextView(this).apply {
            text = "✕ Đóng"; setTextColor(Color.WHITE); textSize = 14f
            gravity = android.view.Gravity.CENTER; setPadding(20, 14, 20, 14)
            background = getDrawable(R.drawable.btn_neon)
            setOnClickListener { removePanel() }
        })

        val c = FrameLayout(this).apply { addView(panel) }
        val lp = WindowManager.LayoutParams(
            (320 * resources.displayMetrics.density).toInt(),
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE, PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.CENTER }
        removePanel()
        wm.addView(c, lp); mappingRoot = c
    }

    private fun removePanel() {
        mappingRoot?.let { runCatching { wm.removeView(it) } }
        mappingRoot = null
    }

    // ============ TRÌNH ĐẶT PHÍM ============
    private fun toggleMapping() {
        if (mappingRoot != null) { closeEditor(); return }
        openEditor()
    }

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

        // Thanh công cụ DẢI DÀI, NHỎ GỌN
        val bar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            background = getDrawable(R.drawable.toolbar_bg)
            setPadding(8, 6, 8, 6)
        }
        fun tool(t: String, action: () -> Unit) {
            val b = TextView(this).apply {
                text = t; textSize = 12f; setTextColor(Color.WHITE)
                setPadding(10, 6, 10, 6)
                background = getDrawable(R.drawable.toolbar_btn)
                setOnClickListener { action() }
            }
            bar.addView(b, LinearLayout.LayoutParams(-2, -2).apply { marginEnd = 4 })
        }

        tool("+Phím")   { addKey(root, KeyConfig("key",   "?",     500f, 300f, 110)) }
        tool("+WASD")   { addKey(root, KeyConfig("joy",   "WASD",  200f, 500f, 240)) }
        tool("+LMB")    { addKey(root, KeyConfig("mouse", "LMB",   900f, 400f, 110)) }
        tool("+RMB")    { addKey(root, KeyConfig("mouse", "RMB",  1000f, 250f, 110)) }
        tool("+Ngắm")   { addKey(root, KeyConfig("aim",   "◎",     800f, 300f, 110)) }
        tool("+Nhảy")   { addKey(root, KeyConfig("key",   "SPC",  1100f, 550f, 110)) }
        tool("+Cuộn")   { addKey(root, KeyConfig("scroll","⇅",    1200f, 400f, 110)) }
        tool("+Xoay")   { addKey(root, KeyConfig("rotate","360°",  400f, 250f, 110)) }
        tool("+Free")   { addKey(root, KeyConfig("free",  "FREE",  350f, 400f, 110)) }
        tool("+Macro")  { addKey(root, KeyConfig("macro", "M1",    350f, 550f, 110)) }
        tool("+Nhóm")   { addKey(root, KeyConfig("group", "G",     500f, 550f, 110)) }
        tool("➕")      { sizeStep(20) }
        tool("➖")      { sizeStep(-20) }
        tool("🗑")      { selected?.let { root.removeView(it) }; selected = null }
        tool("💾")      { closeEditor() }

        val scroll = HorizontalScrollView(this).apply {
            isHorizontalScrollBarEnabled = false; addView(bar)
        }
        root.addView(scroll, FrameLayout.LayoutParams(-2, -2,
            Gravity.TOP or Gravity.CENTER_HORIZONTAL).apply { topMargin = 12 })

        GameStore.mapping(this, gameId).forEach { addKey(root, it) }

        wm.addView(root, WindowManager.LayoutParams(
            -2, -2, WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN, PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.TOP or Gravity.START; width = -1; height = -1 })
        mappingRoot = root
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
        cursor.hide(); super.onDestroy()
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
        text = t; setTextColor(Color.WHITE); textSize = 14f
        background = ContextCompat.getDrawable(this@GameActivity, R.drawable.btn_neon)
        setOnClickListener { action() }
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
        }, FrameLayout.LayoutParams(dp(240), dp(240)).apply {
            gravity = Gravity.CENTER_HORIZONTAL or Gravity.TOP; topMargin = dp(20)
        })

        root.addView(TextView(this).apply {
            text = "🦊 ${game.name}\nTOOL MOUSE PRO"
            textSize = 20f; setTextColor(Color.WHITE); gravity = Gravity.CENTER
            setShadowLayer(20f, 0f, 0f, 0xFF00E5FF.toInt())
        }, FrameLayout.LayoutParams(-1, -2).apply {
            gravity = Gravity.CENTER_HORIZONTAL or Gravity.TOP; topMargin = dp(270)
        })

        val panel = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = ContextCompat.getDrawable(this@GameActivity, R.drawable.fox_menu_bg)
            setPadding(dp(20), dp(16), dp(20), dp(16))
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
            Toast.makeText(this, "Dùng nút 🖱 trên thanh công cụ", Toast.LENGTH_LONG).show()
        })
        panel.addView(neonBtn("⟲ Đổi kiểu con trỏ") {
            cursorStyle = (cursorStyle + 1) % 3; overlay.setStyle(cursorStyle)
        })
        panel.addView(neonBtn("← Quay lại") { finish() })

        root.addView(ScrollView(this).apply { addView(panel) },
            FrameLayout.LayoutParams(dp(360), -2).apply { gravity = Gravity.CENTER })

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

    private fun btn(t: String, action: () -> Unit) = Button(this).apply {
        text = t; setTextColor(Color.WHITE); textSize = 14f
        background = ContextCompat.getDrawable(this, R.drawable.btn_neon)
        setOnClickListener { action() }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL; setPadding(dp(20), dp(20), dp(20), dp(20))
            setBackgroundColor(0xFF001428.toInt())
        }
        root.addView(TextView(this).apply {
            text = "🎯 QUẢN LÝ MACRO"; textSize = 20f; setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
        })
        root.addView(btn("➕ Tạo macro mới") {
            MacroStore.addOrUpdate(this, Macro(name = "Macro ${MacroStore.list(this).size + 1}",
                steps = mutableListOf(MacroStep("tap", 500, 500, 500, 500, 100),
                    MacroStep("wait", duration = 200))))
            refresh()
        })
        listBox = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        root.addView(ScrollView(this).apply { addView(listBox) },
            LinearLayout.LayoutParams(-1, 0, 1f))
        setContentView(root); refresh()
    }

    private fun refresh() {
        listBox.removeAllViews()
        MacroStore.list(this).forEach { m ->
            val row = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                background = ContextCompat.getDrawable(this@MacroActivity, R.drawable.chip_bg)
                setPadding(dp(12), dp(10), dp(12), dp(10))
            }
            row.addView(TextView(this).apply {
                text = "${m.name} — ${m.steps.size} bước — kiểu: ${m.trigger}"
                setTextColor(Color.WHITE); textSize = 14f
            })
            val btns = LinearLayout(this)
            btns.addView(btn("▶ Chạy") { com.toolmousepcm.macro.MacroRunner.run(
                m, com.toolmousepcm.service.TouchAccessibility.instance) })
            btns.addView(btn("⏹ Dừng") { com.toolmousepcm.macro.MacroRunner.stop() })
            btns.addView(btn("🗑 Xóa") { MacroStore.remove(this, m.id); refresh() })
            row.addView(btns)
            listBox.addView(row, LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = dp(8) })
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
    private var panelRoot: FrameLayout? = null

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
            setPadding(dp(16), dp(16), dp(16), dp(16))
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
        vv.setBackgroundColor(Color.BLACK)
        if (Build.VERSION.SDK_INT >= 26) vv.setAudioFocusRequest(AudioManager.AUDIOFOCUS_NONE)
        vv.setVideoURI(Uri.parse("android.resource://$packageName/$bgId"))
        vv.setOnPreparedListener { mp ->
            mp.isLooping = true
            mp.setVolume(0f, 0f)
            val vw = vv.width.coerceAtLeast(1).toFloat()
            val vh = vv.height.coerceAtLeast(1).toFloat()
            val vRatio = vw / vh
            val sRatio = root.width.toFloat() / root.height.toFloat()
            // CENTER_CROP: phủ kín, không lòi viền đen
            if (vRatio > sRatio) { vv.scaleX = vRatio / sRatio; vv.scaleY = 1f }
            else { vv.scaleX = 1f; vv.scaleY = sRatio / vRatio }
            vv.start()
        }
        root.addView(vv, FrameLayout.LayoutParams(-1, -1, Gravity.CENTER))
        root.post {
            vv.requestLayout()
            vv.setOnPreparedListener { mp ->
                mp.isLooping = true; mp.setVolume(0f, 0f)
                val vw = mp.videoWidth.coerceAtLeast(1).toFloat()
                val vh = mp.videoHeight.coerceAtLeast(1).toFloat()
                val vRatio = vw / vh
                val sRatio = root.width.toFloat() / root.height.toFloat()
                if (vRatio > sRatio) { vv.scaleX = vRatio / sRatio; vv.scaleY = 1f }
                else { vv.scaleX = 1f; vv.scaleY = sRatio / vRatio }
                vv.start()
            }
        }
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

        val listView = ListView(this).apply {
            adapter = ArrayAdapter(this@MainActivity,
                android.R.layout.simple_list_item_1, names)
            setOnItemClickListener { _, _, pos, _ ->
                val name = names[pos]; val pkg = pkgs[pos]
                val existing = GameStore.list(this@MainActivity)
                if (existing.any { it.packageName == pkg }) {
                    toast("Game này đã có trong danh sách")
                } else {
                    GameStore.add(this@MainActivity, name, pkg)
                    refreshGames(); toast("Đã thêm: $name")
                    (parent as? FrameLayout)?.removeView(this)
                    panelRoot?.let { runCatching { (it.parent as? ViewGroup)?.removeView(it) } }
                }
            }
        }
        val container = FrameLayout(this).apply {
            setBackgroundColor(0xCC000000.toInt())
            addView(listView, FrameLayout.LayoutParams(-1, -1).apply {
                margins = dp(40)
            })
        }
        val lp = WindowManager.LayoutParams(
            -1, -1, WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE, PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.CENTER }
        val wm = getSystemService(WINDOW_SERVICE) as WindowManager
        wm.addView(container, lp)
        panelRoot = container
        listView.setOnItemLongClickListener { _, _, _, _ ->
            runCatching { wm.removeView(container) }; panelRoot = null; true
        }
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

echo "✅ Xong v3!"
