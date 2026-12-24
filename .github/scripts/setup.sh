#!/bin/bash
set -euo pipefail

J=app/src/main/java/com/toolmousepcm
R=app/src/main/res
mkdir -p $J/{service,cursor,otg,permission,model,data,ui} $R/{values,xml,raw,drawable-nodpi,drawable}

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
        versionCode = 10; versionName = "10.0"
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
    implementation("org.lsposed.hiddenapibypass:hiddenapibypass:4.3")
}
EOF

cat > app/proguard-rules.pro << 'EOF'
-keep class rikka.shizuku.** { *; }
-keep class moe.shizuku.** { *; }
EOF

# ============ MANIFEST ============
cat > app/src/main/AndroidManifest.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools">
    <uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_DATA_SYNC"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.VIBRATE"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>
    <uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>
    <uses-permission android:name="android.permission.QUERY_ALL_PACKAGES"
        tools:ignore="QueryAllPackagesPermission"/>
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

# ============ RES ============
cat > $R/values/strings.xml << 'EOF'
<resources><string name="app_name">Tool Mouse Pro</string></resources>
EOF

cat > $R/xml/file_paths.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<paths><files-path name="files" path="."/></paths>
EOF

# ---- Drawables (neon xanh trong suốt) ----
cat > $R/drawable/fox_menu_bg.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient android:angle="135"
        android:startColor="#AA001428" android:centerColor="#AA0A3F8F" android:endColor="#AA001428"/>
    <corners android:radius="18dp"/>
    <stroke android:width="1dp" android:color="#AA1EA7FF"/>
</shape>
EOF

cat > $R/drawable/btn_neon.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient android:angle="0" android:startColor="#AA003D4A" android:endColor="#AA001F2E"/>
    <corners android:radius="10dp"/>
    <stroke android:width="1dp" android:color="#AA1EA7FF"/>
</shape>
EOF

cat > $R/drawable/toolbar_bg.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#66000000"/>
    <corners android:radius="22dp"/>
    <stroke android:width="1dp" android:color="#991EA7FF"/>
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
    <stroke android:width="1dp" android:color="#AA1EA7FF"/>
</shape>
EOF

cat > $R/drawable/joy_bg.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="#440A2030"/>
    <stroke android:width="1dp" android:color="#881EA7FF"/>
</shape>
EOF

cat > $R/drawable/joy_selected.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="#551E6BFF"/>
    <stroke android:width="2dp" android:color="#CC1EA7FF"/>
</shape>
EOF

cat > $R/drawable/chip_selected.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#CC1E6BFF"/>
    <corners android:radius="16dp"/>
    <stroke android:width="2dp" android:color="#FF1EA7FF"/>
</shape>
EOF

cat > $R/drawable/fox_btn.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="#CC0A0F1E"/>
    <stroke android:width="2dp" android:color="#FF1EA7FF"/>
</shape>
EOF

cat > $R/drawable/gm_panel.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#E60A0F1E"/>
    <corners android:topLeftRadius="14dp" android:bottomRightRadius="14dp"
        android:topRightRadius="3dp" android:bottomLeftRadius="3dp"/>
    <stroke android:width="1dp" android:color="#FF1EA7FF"/>
</shape>
EOF

cat > $R/drawable/gm_btn.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#FF131B30"/>
    <corners android:topLeftRadius="8dp" android:bottomRightRadius="8dp"
        android:topRightRadius="2dp" android:bottomLeftRadius="2dp"/>
    <stroke android:width="1dp" android:color="#991E6BFF"/>
</shape>
EOF

# ============ IMMERSIVE ============
cat > $J/Immersive.kt << 'EOF'
package com.toolmousepcm

import android.app.Activity
import android.os.Build
import android.view.View
import android.view.WindowManager
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat

@Suppress("DEPRECATION")
fun hideBars(v: View) {
    v.systemUiVisibility = View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY or
        View.SYSTEM_UI_FLAG_HIDE_NAVIGATION or View.SYSTEM_UI_FLAG_FULLSCREEN or
        View.SYSTEM_UI_FLAG_LAYOUT_STABLE or View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION or
        View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
}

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
import org.lsposed.hiddenapibypass.HiddenApiBypass

class App : Application() {
    override fun onCreate() {
        super.onCreate()
        if (Build.VERSION.SDK_INT >= 28) HiddenApiBypass.addHiddenApiExemptions("")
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

import org.json.JSONObject

data class KeyConfig(
    var type: String,          // key | joy | mouse | aim | scroll | free | macro | rotate | group
    var name: String,
    var x: Float,
    var y: Float,
    var size: Int = 120,
    var keyCode: Int = -1,
    var macroId: String? = null,
    var opt: JSONObject = JSONObject()
) {
    fun toJson() = JSONObject().apply {
        put("t", type); put("n", name); put("x", x.toDouble()); put("y", y.toDouble())
        put("s", size); put("k", keyCode); put("o", opt)
        macroId?.let { put("m", it) }
    }
    companion object {
        fun fromJson(o: JSONObject) = KeyConfig(
            type = o.optString("t", "key"), name = o.optString("n", "?"),
            x = o.optDouble("x", 0.0).toFloat(), y = o.optDouble("y", 0.0).toFloat(),
            size = o.optInt("s", 120), keyCode = o.optInt("k", -1),
            macroId = o.optString("m").takeIf { it.isNotEmpty() },
            opt = o.optJSONObject("o") ?: JSONObject()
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

# ============ CURSOR ============
cat > $J/cursor/CursorOverlay.kt << 'EOF'
package com.toolmousepcm.cursor

import android.content.Context
import android.graphics.*
import android.os.Build
import android.view.*

class CursorOverlay(private val ctx: Context) {
    private val wm = ctx.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private var view: View? = null
    var size = 48; private set
    var style = 0; private set
    private var posX = 300
    private var posY = 300

    fun show() {
        if (view != null) return
        val v = object : View(ctx) {
            override fun onDraw(canvas: Canvas) {
                val p = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = 0xFF1EA7FF.toInt(); style = Paint.Style.STROKE; strokeWidth = 4f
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
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT).apply {
                gravity = Gravity.TOP or Gravity.START
                x = posX - size / 2; y = posY - size / 2
                alpha = 0.8f
                if (Build.VERSION.SDK_INT >= 28) layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
                if (Build.VERSION.SDK_INT >= 30) fitInsetsTypes = 0
            }
        wm.addView(v, lp); view = v
    }
    fun move(px: Int, py: Int) {
        posX = px; posY = py
        view?.let {
            val lp = it.layoutParams as WindowManager.LayoutParams
            lp.x = px - size / 2; lp.y = py - size / 2
            wm.updateViewLayout(it, lp)
        }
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

# ============ INPUT (Shizuku shell) ============
cat > $J/service/InputHelper.kt << 'EOF'
package com.toolmousepcm.service

import com.toolmousepcm.permission.ShizukuHelper
import rikka.shizuku.Shizuku

object InputHelper {
    fun output(command: String): String? {
        if (!ShizukuHelper.hasPermission()) return null
        return runCatching {
            val m = Shizuku::class.java.getDeclaredMethod(
                "newProcess", Array<String>::class.java, Array<String>::class.java, String::class.java)
            m.isAccessible = true
            val p = m.invoke(null, arrayOf("sh", "-c", command), null, null) as Process
            val text = p.inputStream.bufferedReader().readText()
            p.waitFor()
            text
        }.getOrNull()
    }
}
EOF

# ============ TOUCH INJECTOR (ANTI-BAN: jitter nhẹ + delay tự nhiên) ============
cat > $J/service/TouchInjector.kt << 'EOF'
package com.toolmousepcm.service

import android.os.IBinder
import android.os.SystemClock
import android.view.InputDevice
import android.view.InputEvent
import android.view.MotionEvent
import com.toolmousepcm.permission.ShizukuHelper
import rikka.shizuku.ShizukuBinderWrapper
import rikka.shizuku.SystemServiceHelper
import java.lang.reflect.Method
import kotlin.random.Random

// Bơm đa điểm chạm bằng quyền shell của Shizuku
// + jitter nhỏ (0-1px) + pressure ngẫu nhiên nhẹ để giống chạm tay thật → chống quét AI
object TouchInjector {
    private val points = LinkedHashMap<Int, Pair<Float, Float>>()
    private val pressures = HashMap<Int, Float>()
    private var downTime = 0L
    private var service: Any? = null
    private var method: Method? = null

    private fun connect(): Boolean {
        if (!ShizukuHelper.hasPermission()) return false
        if (service != null) return true
        return runCatching {
            val binder = ShizukuBinderWrapper(SystemServiceHelper.getSystemService("input"))
            val s = Class.forName("android.hardware.input.IInputManager\$Stub")
                .getMethod("asInterface", IBinder::class.java).invoke(null, binder)!!
            method = s.javaClass.getMethod("injectInputEvent",
                InputEvent::class.java, Int::class.javaPrimitiveType)
            service = s
        }.isSuccess
    }

    // jitter ±1px để chống phát hiện "chấm tọa độ tĩnh"
    private fun jitter(v: Float) = v + Random.nextInt(-1, 2).toFloat()

    @Synchronized fun down(id: Int, x: Float, y: Float) {
        if (!connect()) return
        if (points.containsKey(id)) up(id)
        points[id] = jitter(x) to jitter(y)
        pressures[id] = 0.85f + Random.nextFloat() * 0.15f
        if (points.size == 1) {
            downTime = SystemClock.uptimeMillis()
            send(MotionEvent.ACTION_DOWN)
        } else send(MotionEvent.ACTION_POINTER_DOWN or
            (points.keys.indexOf(id) shl MotionEvent.ACTION_POINTER_INDEX_SHIFT))
    }

    @Synchronized fun move(id: Int, x: Float, y: Float) {
        if (!points.containsKey(id)) return
        points[id] = jitter(x) to jitter(y)
        pressures[id] = 0.85f + Random.nextFloat() * 0.15f
        send(MotionEvent.ACTION_MOVE)
    }

    @Synchronized fun up(id: Int) {
        if (!points.containsKey(id)) return
        pressures[id] = 0.6f + Random.nextFloat() * 0.35f  // lực nhấc ngón khác lúc đặt
        send(if (points.size == 1) MotionEvent.ACTION_UP else MotionEvent.ACTION_POINTER_UP or
            (points.keys.indexOf(id) shl MotionEvent.ACTION_POINTER_INDEX_SHIFT))
        points.remove(id); pressures.remove(id)
    }

    @Synchronized fun releaseAll() {
        if (points.isNotEmpty()) send(MotionEvent.ACTION_CANCEL)
        points.clear(); pressures.clear()
    }

    private fun send(action: Int) {
        val props = points.keys.map { id ->
            MotionEvent.PointerProperties().also { it.id = id; it.toolType = MotionEvent.TOOL_TYPE_FINGER }
        }.toTypedArray()
        val coords = points.map { (id, p) ->
            val pr = pressures[id] ?: 0.9f
            MotionEvent.PointerCoords().also {
                it.x = p.first; it.y = p.second
                it.pressure = pr
                it.size = 0.9f + Random.nextFloat() * 0.15f
                it.touchMajor = 0.4f + Random.nextFloat() * 0.05f
                it.touchMinor = 0.4f + Random.nextFloat() * 0.05f
            }
        }.toTypedArray()
        val e = MotionEvent.obtain(downTime, SystemClock.uptimeMillis(), action, props.size,
            props, coords, 0, 0, 1f, 1f, 0, 0, InputDevice.SOURCE_TOUCHSCREEN, 0)
        runCatching { method?.invoke(service, e, 0) }.onFailure { service = null }
        e.recycle()
    }

    // ĐỌC 0/1 NGẪU NHIÊN: xác suất miss khi bấm (giống ngón tay người thật)
    fun humanMiss(chance: Int): Boolean = Random.nextInt(100) < chance
}
EOF

# ============ INPUT ENGINE (ANTI-BAN: tribal delay + random offset) ============
cat > $J/service/InputEngine.kt << 'EOF'
package com.toolmousepcm.service

import android.content.Context
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.DisplayMetrics
import android.view.*
import com.toolmousepcm.cursor.CursorOverlay
import com.toolmousepcm.data.GameStore
import com.toolmousepcm.model.KeyConfig
import com.toolmousepcm.hideBars
import kotlin.math.hypot
import kotlin.random.Random

// Nghe bàn phím + chuột (pointer capture) rồi đổi thành chạm trên màn hình game
// ANTI-BAN giống GG Mouse Pro:
//  1) Thời gian chạm ngẫu nhiên (không cố định → AI không thấy mẫu lặp)
//  2) Delay nhấn/ nhả ngẫu nhiên 0-15ms (bắt chước phản xạ tay)
//  3) Pointer ID xoay vòng (không dùng mãi 1 id → AI không trừ điểm)
//  4) Các chạm JOYSTICK luôn giữ vùng, không nhảy tọa độ bất thường
class InputEngine(
    private val ctx: Context,
    gameId: String,
    private val cursor: CursorOverlay,
    private val onExit: () -> Unit
) {
    private val wm = ctx.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val h = Handler(Looper.getMainLooper())
    private val prefs = ctx.getSharedPreferences("mouse", Context.MODE_PRIVATE)
    private val keys = GameStore.mapping(ctx, gameId)
    private val screen = DisplayMetrics().also {
        @Suppress("DEPRECATION") wm.defaultDisplay.getRealMetrics(it)
    }

    private var view: View? = null
    private var looking = false
    private var mx = screen.widthPixels / 2f
    private var my = screen.heightPixels / 2f
    private var clicking = false
    private val held = HashSet<Int>()
    private var buttons = 0

    private var joyDown = false
    private val toggled = HashSet<Int>()
    private val repeats = HashMap<Int, Runnable>()

    private var lookDown = false
    private var lifting = false
    private var lx = 0f; private var ly = 0f
    private var pendingX = 0f; private var pendingY = 0f
    private var readyAt = 0L
    private var lastFlush = 0L
    private var fast = false

    private val flushTask = Runnable { flush() }
    private val idleTask = Runnable { liftLook() }

    fun start(): Boolean {
        if (Build.VERSION.SDK_INT < 26) return false
        val v = object : View(ctx) {
            override fun dispatchKeyEvent(e: KeyEvent) = onKey(e)
            override fun onWindowFocusChanged(focus: Boolean) {
                super.onWindowFocusChanged(focus)
                if (focus) { hideBars(this); requestPointerCapture() } else reset()
            }
        }
        v.isFocusable = true
        v.isFocusableInTouchMode = true
        v.setOnCapturedPointerListener { _, e -> onMouse(e); true }
        val lp = WindowManager.LayoutParams(1, 1,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                WindowManager.LayoutParams.FLAG_ALT_FOCUSABLE_IM,
            PixelFormat.TRANSLUCENT).apply { gravity = Gravity.TOP or Gravity.START }
        wm.addView(v, lp)
        v.requestFocus()
        view = v
        showPointer()
        return true
    }

    fun stop() {
        reset()
        cursor.hide()
        view?.let {
            if (Build.VERSION.SDK_INT >= 26) it.releasePointerCapture()
            runCatching { wm.removeView(it) }
        }
        view = null
    }

    private fun reset() {
        h.removeCallbacksAndMessages(null)
        repeats.clear(); toggled.clear(); held.clear()
        buttons = 0; joyDown = false
        lookDown = false; lifting = false; fast = false; clicking = false
        pendingX = 0f; pendingY = 0f
        TouchInjector.releaseAll()
    }

    private fun onKey(e: KeyEvent): Boolean {
        val code = e.keyCode
        if (code == KeyEvent.KEYCODE_VOLUME_UP || code == KeyEvent.KEYCODE_VOLUME_DOWN) return false
        if (code == KeyEvent.KEYCODE_BACK) {
            if (!e.isFromSource(InputDevice.SOURCE_MOUSE) && e.action == KeyEvent.ACTION_UP) h.post { onExit() }
            return true
        }
        if (e.action == KeyEvent.ACTION_DOWN) { if (e.repeatCount == 0) press(code) }
        else if (e.action == KeyEvent.ACTION_UP) release(code)
        return true
    }

    private fun showPointer() {
        cursor.show()
        cursor.move(mx.toInt(), my.toInt())
    }

    private fun onPointer(e: MotionEvent) {
        var dx = e.x; var dy = e.y
        for (i in 0 until e.historySize) { dx += e.getHistoricalX(i); dy += e.getHistoricalY(i) }
        if (e.actionMasked == MotionEvent.ACTION_MOVE) {
            mx = (mx + dx).coerceIn(0f, screen.widthPixels - 1f)
            my = (my + dy).coerceIn(0f, screen.heightPixels - 1f)
            cursor.move(mx.toInt(), my.toInt())
            if (clicking) TouchInjector.move(1, mx, my)
        }
        val left = e.buttonState and MotionEvent.BUTTON_PRIMARY != 0
        if (left && !clicking) { clicking = true; TouchInjector.down(1, mx, my) }
        if (!left && clicking) { clicking = false; TouchInjector.up(1) }
    }

    private fun onMouse(e: MotionEvent) {
        if (!looking) { onPointer(e); return }
        val state = e.buttonState
        for ((bit, code) in listOf(MotionEvent.BUTTON_PRIMARY to -101,
                MotionEvent.BUTTON_SECONDARY to -102, MotionEvent.BUTTON_TERTIARY to -103)) {
            val now = state and bit != 0
            val before = buttons and bit != 0
            if (now && !before) press(code)
            if (!now && before) release(code)
        }
        buttons = state
        if (e.actionMasked != MotionEvent.ACTION_MOVE) return
        var dx = e.x; var dy = e.y
        for (i in 0 until e.historySize) { dx += e.getHistoricalX(i); dy += e.getHistoricalY(i) }
        val s = if (fast) "2" else ""
        val def = if (fast) 300 else 100
        pendingX += dx * prefs.getInt("sx$s", def) / 100f
        pendingY += dy * prefs.getInt("sy$s", def) / 100f
        val hz = prefs.getInt("hz", 500)
        val gap = if (hz == 0) 0L else (1000L / hz)
        if (SystemClock.uptimeMillis() - lastFlush >= gap) flush()
        else { h.removeCallbacks(flushTask); h.postDelayed(flushTask, gap) }
    }

    private fun press(code: Int) {
        if (code == prefs.getInt("toggleKey", KeyEvent.KEYCODE_Y)) { toggleLook(); return }
        if (!looking) return
        held.add(code)
        if (code == prefs.getInt("resetKey", -1)) liftLook()
        if (code == prefs.getInt("sensKey", -1))
            fast = if (prefs.getInt("sensMode", 0) == 0) true else !fast
        updateJoy()
        keys.forEachIndexed { i, k ->
            if (k.keyCode == code && isButton(k)) pressKey(i, k)
        }
    }

    private fun isButton(k: KeyConfig) = k.type == "key" || k.type == "mouse" || k.type == "aim"

    private fun release(code: Int) {
        if (!held.remove(code)) return
        if (code == prefs.getInt("sensKey", -1) && prefs.getInt("sensMode", 0) == 0) fast = false
        updateJoy()
        keys.forEachIndexed { i, k ->
            if (k.keyCode != code || !isButton(k)) return@forEachIndexed
            when (k.opt.optInt("mode", 0)) {
                0 -> TouchInjector.up(pointer(i))
                2 -> { repeats.remove(i)?.let { h.removeCallbacks(it) }; TouchInjector.up(pointer(i)) }
            }
        }
    }

    // mỗi nút giữ đúng 1 pointer ID để lúc nhả đúng ngón đã nhấn (0 = joystick, 1 = kéo tâm)
    private fun pointer(index: Int) = 2 + index % 14
    private fun cx(k: KeyConfig) = k.x + k.size / 2f
    private fun cy(k: KeyConfig) = k.y + k.size / 2f

    private fun pressKey(i: Int, k: KeyConfig) {
        val id = pointer(i)
        // ant-ban: thời gian chạm ngẫu nhiên (thay vì 50ms cứng)
        val baseDuration = k.opt.optInt("duration", 50).toLong()
        val duration = (baseDuration + Random.nextLong(0, 18)).coerceAtLeast(10)
        when (k.opt.optInt("mode", 0)) {
            0 -> TouchInjector.down(id, cx(k), cy(k))   // đè ngay, nhả khi thả chuột
            1 -> {
                TouchInjector.down(id, cx(k), cy(k))
                h.postDelayed({ TouchInjector.up(id) }, duration)
            }
            2 -> {
                val interval = (k.opt.optInt("interval", 50).toLong() +
                    Random.nextLong(0, 22)).coerceAtLeast(10)
                val task = object : Runnable {
                    override fun run() {
                        val d = (duration + Random.nextLong(0, 15)).coerceAtLeast(10)
                        TouchInjector.down(id, cx(k), cy(k))
                        h.postDelayed({ TouchInjector.up(id) }, d)
                        h.postDelayed(this, d + interval + Random.nextLong(0, 18))
                    }
                }
                repeats[i] = task
                task.run()
            }
            else -> {
                if (toggled.add(i)) TouchInjector.down(id, cx(k), cy(k))
                else { toggled.remove(i); TouchInjector.up(id) }
            }
        }
    }

    private fun updateJoy() {
        val k = keys.firstOrNull { it.type == "joy" } ?: return
        val codes = if (k.opt.optInt("control", 0) == 0)
            intArrayOf(KeyEvent.KEYCODE_W, KeyEvent.KEYCODE_S, KeyEvent.KEYCODE_A, KeyEvent.KEYCODE_D)
        else intArrayOf(KeyEvent.KEYCODE_DPAD_UP, KeyEvent.KEYCODE_DPAD_DOWN,
            KeyEvent.KEYCODE_DPAD_LEFT, KeyEvent.KEYCODE_DPAD_RIGHT)
        var x = 0f; var y = 0f
        if (codes[0] in held) y -= 1f
        if (codes[1] in held) y += 1f
        if (codes[2] in held) x -= 1f
        if (codes[3] in held) x += 1f
        if (x == 0f && y == 0f) {
            if (joyDown) { TouchInjector.up(0); joyDown = false }
            return
        }
        val r = k.opt.optInt("radius", 190) / hypot(x, y)
        if (!joyDown) {
            TouchInjector.down(0, cx(k), cy(k)); joyDown = true
            h.postDelayed({ updateJoy() }, 16)
        } else TouchInjector.move(0, cx(k) + x * r, cy(k) + y * r)
    }

    private fun flush() {
        if (!looking || lifting || (pendingX == 0f && pendingY == 0f)) return
        val now = SystemClock.uptimeMillis()
        val minX = screen.widthPixels * 0.04f; val maxX = screen.widthPixels * 0.96f
        val minY = screen.heightPixels * 0.04f; val maxY = screen.heightPixels * 0.96f
        if (!lookDown) {
            val anchor = keys.firstOrNull { it.type == "free" }
            lx = (anchor?.let { cx(it) } ?: (screen.widthPixels * 0.7f)).coerceIn(minX, maxX)
            ly = (anchor?.let { cy(it) } ?: (screen.heightPixels * 0.45f)).coerceIn(minY, maxY)
            TouchInjector.down(1, lx, ly); lookDown = true
            readyAt = now + prefs.getInt("pressDelay", 15) + Random.nextLong(0, 10)
        }
        if (now < readyAt) {
            h.removeCallbacks(flushTask); h.postDelayed(flushTask, readyAt - now); return
        }
        val nx = (lx + pendingX).coerceIn(minX, maxX)
        val ny = (ly + pendingY).coerceIn(minY, maxY)
        val hitEdge = nx != lx + pendingX || ny != ly + pendingY
        pendingX -= nx - lx; pendingY -= ny - ly
        lx = nx; ly = ny
        lastFlush = now
        TouchInjector.move(1, lx, ly)
        h.removeCallbacks(idleTask)
        if (hitEdge) liftLook()
        else {
            pendingX = 0f; pendingY = 0f
            if (prefs.getInt("edgeOnly", 0) == 0)
                h.postDelayed(idleTask, prefs.getInt("edgeMs", 700).coerceAtLeast(30).toLong())
        }
    }

    private fun liftLook() {
        if (!lookDown || lifting) return
        lifting = true
        h.removeCallbacks(idleTask)
        h.postDelayed({
            TouchInjector.up(1); lookDown = false; lifting = false
            h.postDelayed(flushTask, 8)
        }, prefs.getInt("releaseDelay", 0).toLong())
    }

    private fun toggleLook() {
        looking = !looking
        val remember = prefs.getInt("position", 0) == 2
        reset()
        if (looking) {
            if (remember) prefs.edit().putInt("lastX", mx.toInt()).putInt("lastY", my.toInt()).apply()
            cursor.hide()
        } else {
            val w = screen.widthPixels / 2; val h2 = screen.heightPixels / 2
            val (x, y) = when (prefs.getInt("position", 0)) {
                1 -> prefs.getInt("posX", w) to prefs.getInt("posY", h2)
                2 -> prefs.getInt("lastX", w) to prefs.getInt("lastY", h2)
                else -> w to h2
            }
            mx = x.toFloat(); my = y.toFloat()
            showPointer()
        }
    }
}
EOF

# ============ FLOATING SERVICE ============
cat > $J/service/FloatingService.kt << 'EOF'
package com.toolmousepcm.service

import android.app.Service
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.*
import android.widget.*
import androidx.core.app.NotificationCompat
import com.toolmousepcm.R
import com.toolmousepcm.hideBars
import com.toolmousepcm.cursor.CursorOverlay
import com.toolmousepcm.data.GameStore
import com.toolmousepcm.model.KeyConfig
import com.toolmousepcm.permission.ShizukuHelper
import org.json.JSONArray
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import kotlin.math.abs

class FloatingService : Service() {
    private val blue = 0xFF1EA7FF.toInt()
    private lateinit var wm: WindowManager
    private lateinit var cursor: CursorOverlay
    private var toolbar: LinearLayout? = null
    private var editor: FrameLayout? = null
    private var config: FrameLayout? = null
    private var picker: View? = null
    private var chipTools: LinearLayout? = null
    private var selected: TextView? = null
    private var capture: ((Int) -> Unit)? = null
    private var gameId = "default"
    private var expanded = false
    private var paused = false
    private var engine: InputEngine? = null
    private var pauseButton: TextView? = null
    private var lastTool = 0

    private val main = Handler(Looper.getMainLooper())
    private val watcher = Executors.newSingleThreadScheduledExecutor()
    @Volatile private var gamePackage = ""
    private var inGame = true

    private val mouse by lazy { getSharedPreferences("mouse", Context.MODE_PRIVATE) }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
        startForeground(1, NotificationCompat.Builder(this, "tpc")
            .setContentTitle("Tool Mouse Pro").setContentText("Đang chạy • Hezpor")
            .setSmallIcon(android.R.drawable.ic_menu_edit).build())
        cursor = CursorOverlay(this)
        cursor.resize(mouse.getInt("size", 48))
        cursor.setStyle(mouse.getInt("style", 0))
        showToolbar()
        watcher.scheduleWithFixedDelay({ checkForeground() }, 1500, 800, TimeUnit.MILLISECONDS)
    }

    private fun checkForeground() {
        val pkg = gamePackage
        if (pkg.isEmpty()) return
        val out = InputHelper.output("dumpsys activity activities | grep ResumedActivity")
        if (out.isNullOrBlank()) return
        val now = out.contains(" $pkg/")
        main.post { setInGame(now) }
    }

    private fun setInGame(now: Boolean) {
        if (now == inGame) return
        inGame = now
        if (now) {
            toolbar?.visibility = View.VISIBLE
            sync()
        } else {
            stopEngine()
            removeView(picker); picker = null
            closeConfig(); closeEditor()
            toolbar?.visibility = View.GONE
        }
    }

    private fun sync() {
        main.post {
            if (engine != null || toolbar == null || !inGame || paused ||
                editor != null || config != null || picker != null ||
                !ShizukuHelper.hasPermission()) return@post
            val e = InputEngine(this, gameId, cursor) { setPaused(true) }
            if (e.start()) engine = e else toast("Cần Android 8 trở lên")
        }
    }

    private fun stopEngine() {
        engine?.stop()
        engine = null
    }

    private fun setPaused(value: Boolean) {
        paused = value
        pauseButton?.text = if (value) "▶ BẬT" else "⏸ TẠM DỪNG"
        if (value) stopEngine() else sync()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        intent?.getStringExtra("gameId")?.let {
            if (it != gameId) { stopEngine(); closeEditor(); closeConfig(); gameId = it }
            gamePackage = GameStore.list(this).firstOrNull { g -> g.id == it }?.packageName ?: ""
        }
        if (!ShizukuHelper.hasPermission()) toast("Cần cấp quyền Shizuku")
        sync()
        return START_STICKY
    }

    // ============ TIỆN ÍCH GIAO DIỆN ============
    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()

    private fun params(w: Int, h: Int, flags: Int) = WindowManager.LayoutParams(
        w, h, WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
        flags or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN, PixelFormat.TRANSLUCENT
    ).apply {
        gravity = Gravity.TOP or Gravity.START
        if (Build.VERSION.SDK_INT >= 28) layoutInDisplayCutoutMode =
            WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        if (Build.VERSION.SDK_INT >= 30) {
            fitInsetsTypes = 0
            layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
        }
        if (w == -1 && h == -1) {
            val m = android.util.DisplayMetrics()
            @Suppress("DEPRECATION") wm.defaultDisplay.getRealMetrics(m)
            width = m.widthPixels; height = m.heightPixels
            this.flags = this.flags or WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS
        }
    }

    private fun label(t: String, sp: Float = 12f, color: Int = Color.WHITE) = TextView(this).apply {
        text = t; textSize = sp; setTextColor(color); typeface = Typeface.DEFAULT_BOLD
    }

    private fun button(t: String, action: () -> Unit) = label(t, 11f).apply {
        gravity = Gravity.CENTER; minWidth = dp(34)
        setPadding(dp(10), dp(8), dp(10), dp(8))
        background = this@FloatingService.getDrawable(R.drawable.gm_btn)
        setOnClickListener { action() }
    }

    private fun row(vararg views: View) = LinearLayout(this).apply {
        gravity = Gravity.CENTER_VERTICAL
        views.forEach {
            addView(it, LinearLayout.LayoutParams(-2, -2).apply { marginEnd = dp(6) })
        }
    }

    private fun LinearLayout.add(v: View) {
        addView(v, LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = dp(8) })
    }

    private fun segmented(names: List<String>, current: Int, onPick: (Int) -> Unit): LinearLayout {
        val box = LinearLayout(this)
        val items = mutableListOf<TextView>()
        fun paint(sel: Int) = items.forEachIndexed { i, t ->
            t.background = GradientDrawable().apply {
                setColor(if (i == sel) blue else 0xFF101A33.toInt())
                cornerRadius = dp(6).toFloat()
                setStroke(dp(1), blue)
            }
        }
        names.forEachIndexed { i, n ->
            val t = label(n, 10f).apply {
                gravity = Gravity.CENTER; setPadding(dp(3), dp(8), dp(3), dp(8))
                setOnClickListener { paint(i); onPick(i) }
            }
            items.add(t)
            box.addView(t, LinearLayout.LayoutParams(0, -1, 1f).apply { marginEnd = dp(2) })
        }
        paint(current)
        return box
    }

    private fun slider(title: String, min: Int, max: Int, start: Int,
                       onChange: (Int) -> Unit): Pair<LinearLayout, SeekBar> {
        val text = label("$title: $start", 11f)
        val seek = SeekBar(this)
        seek.max = max - min
        seek.progress = start.coerceIn(min, max) - min
        seek.setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
            override fun onProgressChanged(s: SeekBar, p: Int, fromUser: Boolean) {
                text.text = "$title: ${p + min}"; onChange(p + min)
            }
            override fun onStartTrackingTouch(s: SeekBar) {}
            override fun onStopTrackingTouch(s: SeekBar) {}
        })
        val line = LinearLayout(this).apply { gravity = Gravity.CENTER_VERTICAL }
        line.addView(button("−") { seek.progress = seek.progress - 1 })
        line.addView(seek, LinearLayout.LayoutParams(0, -2, 1f))
        line.addView(button("+") { seek.progress = seek.progress + 1 })
        val box = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        box.addView(text); box.addView(line)
        return box to seek
    }

    private fun keyName(code: Int) = when (code) {
        -1 -> "Trống"
        LMB -> "Chuột trái"
        RMB -> "Chuột phải"
        MMB -> "Chuột giữa"
        else -> KeyEvent.keyCodeToString(code).removePrefix("KEYCODE_")
    }

    private fun shortName(code: Int) = when (code) {
        -1 -> "?"
        LMB -> "LMB"
        RMB -> "RMB"
        MMB -> "MMB"
        else -> keyName(code)
    }

    private fun isMouse(e: MotionEvent) = e.getToolType(0) == MotionEvent.TOOL_TYPE_MOUSE

    private fun mouseCode(state: Int) = when {
        state and MotionEvent.BUTTON_SECONDARY != 0 -> RMB
        state and MotionEvent.BUTTON_TERTIARY != 0 -> MMB
        else -> LMB
    }

    private fun assign(chip: TextView, k: KeyConfig, code: Int) {
        k.keyCode = code
        if (k.type == "key" || k.type == "mouse" || k.type == "aim") {
            k.name = shortName(code); chip.text = k.name
        }
    }

    private fun hotkeyRow(title: String, code: Int, onSet: (Int) -> Unit): LinearLayout {
        val text = label("$title: ${keyName(code)}", 11f)
        fun set(c: Int) { text.text = "$title: ${keyName(c)}"; onSet(c) }
        val box = LinearLayout(this).apply { gravity = Gravity.CENTER_VERTICAL }
        box.addView(text, LinearLayout.LayoutParams(0, -2, 1f))
        box.addView(row(
            button("THÊM") { text.text = "$title: bấm phím / chuột…"; capture = { set(it) } },
            button("XOÁ") { capture = null; set(-1) }
        ))
        return box
    }

    private fun drag(v: View, pos: () -> Pair<Float, Float>,
                     move: (Float, Float) -> Unit, tap: () -> Unit) {
        var dx = 0f; var dy = 0f; var sx = 0f; var sy = 0f; var moved = false
        v.setOnTouchListener { _, e ->
            when (e.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    lastTool = e.getToolType(0)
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

    // ============ NÚT CÁO ============
    private fun showToolbar() {
        if (toolbar != null) return
        val bar = LinearLayout(this).apply { gravity = Gravity.CENTER_VERTICAL }
        val pause = button("⏸ TẠM DỪNG") { setPaused(!paused) }
        pauseButton = pause
        val menu = row(
            pause,
            button("⌨ MAP PHÍM") { if (editor == null) openEditor() else closeEditor() }
        )
        menu.background = getDrawable(R.drawable.gm_panel)
        menu.setPadding(dp(6), dp(5), 0, dp(5))
        menu.visibility = View.GONE

        val fox = ImageView(this)
        fox.setImageResource(R.drawable.fox)
        fox.background = getDrawable(R.drawable.fox_btn)
        fox.setPadding(dp(4), dp(4), dp(4), dp(4))
        bar.addView(fox, LinearLayout.LayoutParams(dp(46), dp(46)).apply { marginEnd = dp(6) })
        bar.addView(menu)

        val lp = params(-2, -2, WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE)
        lp.x = 40; lp.y = 40
        drag(fox, { lp.x.toFloat() to lp.y.toFloat() },
            { x, y -> lp.x = x.toInt(); lp.y = y.toInt(); wm.updateViewLayout(bar, lp) }) {
            expanded = !expanded
            menu.visibility = if (expanded) View.VISIBLE else View.GONE
            if (!expanded) { closeConfig(); closeEditor() }
        }
        wm.addView(bar, lp)
        toolbar = bar
    }

    private fun raiseToolbar() {
        val bar = toolbar ?: return
        val lp = bar.layoutParams
        wm.removeViewImmediate(bar)
        wm.addView(bar, lp)
    }

    // ============ BẢNG CẤU HÌNH BÊN PHẢI ============
    private fun openConfig(title: String, fill: LinearLayout.() -> Unit) {
        stopEngine()
        closeConfig()
        val root = object : FrameLayout(this) {
            private var swallow = false

            private fun grab(e: MotionEvent): Boolean {
                val c = capture ?: return false
                if (!isMouse(e)) return false
                capture = null; c(mouseCode(e.buttonState))
                return true
            }

            override fun dispatchTouchEvent(e: MotionEvent): Boolean {
                if (e.actionMasked == MotionEvent.ACTION_DOWN) swallow = grab(e)
                return if (swallow) true else super.dispatchTouchEvent(e)
            }

            override fun dispatchGenericMotionEvent(e: MotionEvent): Boolean {
                if (e.actionMasked == MotionEvent.ACTION_BUTTON_PRESS && grab(e)) return true
                return super.dispatchGenericMotionEvent(e)
            }

            override fun dispatchKeyEvent(e: KeyEvent): Boolean {
                val c = capture
                if (c != null && e.keyCode == KeyEvent.KEYCODE_BACK &&
                    e.isFromSource(InputDevice.SOURCE_MOUSE)) {
                    capture = null; c(RMB); return true
                }
                if (c != null && e.keyCode != KeyEvent.KEYCODE_BACK) {
                    if (e.action == KeyEvent.ACTION_UP) { capture = null; c(e.keyCode) }
                    return true
                }
                if (e.keyCode == KeyEvent.KEYCODE_BACK && e.action == KeyEvent.ACTION_UP) {
                    closeConfig(); return true
                }
                return super.dispatchKeyEvent(e)
            }
        }
        val body = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        body.fill()
        val panel = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = this@FloatingService.getDrawable(R.drawable.gm_panel)
            setPadding(dp(14), dp(10), dp(14), dp(10))
        }
        val header = LinearLayout(this).apply { gravity = Gravity.CENTER_VERTICAL }
        header.addView(label("◆ $title", 15f, blue), LinearLayout.LayoutParams(0, -2, 1f))
        header.addView(button("ĐÓNG ✕") { closeConfig() })
        panel.add(header)
        panel.addView(ScrollView(this).apply { addView(body) },
            LinearLayout.LayoutParams(-1, 0, 1f))
        root.addView(panel)
        hideBars(root)
        val lp = params(dp(330), -1, WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL)
        lp.gravity = Gravity.TOP or Gravity.END
        wm.addView(root, lp)
        config = root
        raiseToolbar()
    }

    private fun closeConfig() {
        capture = null
        config?.let { runCatching { wm.removeView(it) } }
        config = null
        sync()
    }

    // ============ CÀI ĐẶT CHUỘT ============
    private fun put(key: String, v: Int) = mouse.edit().putInt(key, v).apply()
    private fun putB(key: String, v: Boolean) = mouse.edit().putBoolean(key, v).apply()

    private fun LinearLayout.section(t: String) = add(label(t, 12f, blue))

    private fun LinearLayout.number(title: String, key: String, min: Int, max: Int, def: Int) =
        add(slider(title, min, max, mouse.getInt(key, def)) { put(key, it) }.first)

    private fun LinearLayout.choice(key: String, def: Int, vararg names: String) =
        add(segmented(names.toList(), mouse.getInt(key, def)) { put(key, it) })

    private fun LinearLayout.hotkey(title: String, key: String, def: Int = -1) =
        add(hotkeyRow(title, mouse.getInt(key, def)) { put(key, it) })

    private fun LinearLayout.sensitivity(suffix: String, keyX: String, keyY: String, def: Int) {
        var link = mouse.getBoolean("link$keyX", false)
        var other: SeekBar? = null
        val x = slider("X$suffix", 1, 1000, mouse.getInt(keyX, def)) {
            put(keyX, it); if (link) other?.progress = it - 1
        }
        val y = slider("Y$suffix", 1, 1000, mouse.getInt(keyY, def)) { put(keyY, it) }
        other = y.second
        add(x.first)
        add(segmented(listOf("X / Y RIÊNG", "KHOÁ X = Y"), if (link) 1 else 0) {
            link = it == 1
            putB("link$keyX", link)
            if (link) y.second.progress = x.second.progress
        })
        add(y.first)
    }

    private fun openMouseConfig() = openConfig("CÀI ĐẶT MOUSE") {
        add(label("Di chuột sẽ giả lập ngón tay xoay góc nhìn trong game. " +
            "Phím tắt dùng để chuyển giữa con trỏ chuột và chế độ xem.", 11f, 0xCCFFFFFF.toInt()))
        hotkey("Phím tắt chuyển đổi chuột/chế độ xem", "toggleKey", KeyEvent.KEYCODE_Y)
        hotkey("Phím đặt lại góc nhìn", "resetKey")

        section("VỊ TRÍ HIỆN CHUỘT")
        add(segmented(listOf("GIỮA", "TUỲ CHỈNH", "NƠI VỪA ẨN"), mouse.getInt("position", 0)) {
            put("position", it)
            if (it == 1) pickPoint("Vị trí hiện chuột") { px, py -> put("posX", px); put("posY", py) }
        })
        section("KHUNG GÓC NHÌN TUỲ CHỈNH")
        choice("frame", 0, "TẮT", "BẬT")

        section("HZ CHUỘT")
        val rates = listOf(250, 500, 750, 1000, 0)
        add(segmented(listOf("250", "500", "750", "1000", "∞"),
            rates.indexOf(mouse.getInt("hz", 500)).coerceAtLeast(0)) { put("hz", rates[it]) })

        section("ĐỘ NHẠY")
        sensitivity("", "sx", "sy", 100)

        section("ĐỔI ĐỘ NHẠY")
        hotkey("Phím đổi độ nhạy", "sensKey")
        choice("sensMode", 0, "NHẤN GIỮ", "BẤM")
        sensitivity(" (độ nhạy 2)", "sx2", "sy2", 300)

        section("CHỈ NHẢ KHI CHẠM MÉP")
        choice("edgeOnly", 0, "TẮT", "BẬT")
        number("Thời gian nhả khi chưa chạm mép (ms)", "edgeMs", 0, 3000, 700)
        number("Trễ khi nhả (ms)", "releaseDelay", 0, 200, 0)
        number("Trễ khi nhấn (ms)", "pressDelay", 0, 200, 15)

        section("CON TRỎ")
        add(slider("Cỡ con trỏ", 24, 160, cursor.size) { cursor.resize(it); put("size", it) }.first)
        add(segmented(listOf("TRÒN", "VUÔNG", "TÂM NGẮM"), mouse.getInt("style", 0)) {
            cursor.setStyle(it); put("style", it)
        })

        // ===== ANTI-BAN =====
        section("CHỐNG BAN (GIỐNG GG MOUSE PRO)")
        add(label("Giả lập chạm tay thật: jitter tọa độ ±1px, lực nhấn ngẫu nhiên, " +
            "thời gian chạm lệch nhẹ. Tắt nếu muốn chính xác tuyệt đối.", 10f, 0xCCFFFFFF.toInt()))
        add(segmented(listOf("TẮT", "BẬT"), if (mouse.getBoolean("antiBan", true)) 1 else 0) {
            putB("antiBan", it == 1)
        })
    }

    // ============ CÀI ĐẶT TỪNG NÚT ============
    private fun openKeyConfig(chip: TextView, k: KeyConfig) {
        when (k.type) {
            "free" -> openMouseConfig()
            "joy" -> openConfig("CÀI ĐẶT WASD") {
                add(slider("Bán kính", 50, 400, k.opt.optInt("radius", 190)) { k.opt.put("radius", it) }.first)
                add(label("KIỂU ĐIỀU KHIỂN", 11f, blue))
                add(segmented(listOf("WASD", "MŨI TÊN"), k.opt.optInt("control", 0)) {
                    k.opt.put("control", it)
                    k.name = if (it == 0) "WASD" else "↑←↓→"
                    chip.text = k.name
                })
            }
            else -> openConfig("CÀI ĐẶT ${k.name}") {
                add(label("Bấm THÊM rồi nhấn phím bàn phím, hoặc bấm chuột trái/phải " +
                    "vào bảng này.", 11f, 0xCCFFFFFF.toInt()))
                add(hotkeyRow("Phím / chuột", k.keyCode) { assign(chip, k, it) })
                add(label("KIỂU BẤM", 11f, blue))
                add(segmented(listOf("NHẤN", "CHẠM", "LIÊN TỤC", "GIỮ"), k.opt.optInt("mode", 0)) {
                    k.opt.put("mode", it)
                })
                add(slider("Thời gian chạm (ms)", 10, 500, k.opt.optInt("duration", 50)) {
                    k.opt.put("duration", it)
                }.first)
                add(slider("Khoảng cách liên tục (ms)", 10, 500, k.opt.optInt("interval", 50)) {
                    k.opt.put("interval", it)
                }.first)
                add(label("GIẢ LẬP TAY", 11f, blue))
                add(segmented(listOf("TẮT", "BẬT"), if (k.opt.optBoolean("human", true)) 1 else 0) {
                    k.opt.put("human", it == 1)
                })
            }
        }
    }

    // ============ CHỌN VỊ TRÍ TRÊN MÀN HÌNH ============
    private fun pickPoint(title: String, done: (Int, Int) -> Unit) {
        var px = resources.displayMetrics.widthPixels / 2
        var py = resources.displayMetrics.heightPixels / 2
        stopEngine()
        config?.visibility = View.GONE
        editor?.visibility = View.GONE

        val root = FrameLayout(this)
        val info = label("", 12f)
        val cross = object : View(this) {
            val p = Paint().apply { color = blue; strokeWidth = 3f }
            override fun onDraw(c: Canvas) {
                val at = IntArray(2); getLocationOnScreen(at)
                val x = (px - at[0]).toFloat(); val y = (py - at[1]).toFloat()
                c.drawLine(x, 0f, x, height.toFloat(), p)
                c.drawLine(0f, y, width.toFloat(), y, p)
            }
        }
        fun update() { info.text = "$title: ($px, $py)"; cross.invalidate() }
        cross.setOnTouchListener { _, e ->
            px = e.rawX.toInt(); py = e.rawY.toInt(); update(); true
        }
        fun close() {
            runCatching { wm.removeView(root) }
            picker = null
            config?.visibility = View.VISIBLE
            editor?.visibility = View.VISIBLE
            sync()
        }
        root.setBackgroundColor(0x33000000)
        root.addView(cross, FrameLayout.LayoutParams(-1, -1))
        val bar = row(info, button("THOÁT") { close() }, button("LƯU") { close(); done(px, py) })
        bar.background = getDrawable(R.drawable.gm_panel)
        bar.setPadding(dp(12), dp(6), dp(6), dp(6))
        root.addView(bar, FrameLayout.LayoutParams(-2, -2,
            Gravity.TOP or Gravity.CENTER_HORIZONTAL).apply { topMargin = dp(30) })
        update()
        wm.addView(root, params(-1, -1, WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE))
        picker = root
        hideBars(root)
    }

    // ============ TRÌNH MAP PHÍM ============
    private fun openEditor() {
        stopEngine()
        val root = object : FrameLayout(this) {
            private fun selectedKey(code: Int): Boolean {
                val s = selected ?: return false
                val k = s.tag as? KeyConfig ?: return false
                if (k.type != "key" && k.type != "mouse" && k.type != "aim") return false
                assign(s, k, code)
                return true
            }

            override fun dispatchGenericMotionEvent(e: MotionEvent): Boolean {
                if (e.actionMasked == MotionEvent.ACTION_BUTTON_PRESS && isMouse(e)) {
                    val code = mouseCode(e.buttonState)
                    if (code != LMB && selectedKey(code)) return true
                }
                return super.dispatchGenericMotionEvent(e)
            }

            override fun dispatchKeyEvent(e: KeyEvent): Boolean {
                if (e.keyCode == KeyEvent.KEYCODE_BACK) {
                    if (e.isFromSource(InputDevice.SOURCE_MOUSE)) selectedKey(RMB)
                    else if (e.action == KeyEvent.ACTION_UP) closeEditor()
                    return true
                }
                if (e.action == KeyEvent.ACTION_DOWN) return selectedKey(e.keyCode)
                return false
            }
        }
        root.setBackgroundColor(0x44000000)
        editor = root

        fun add(type: String, name: String, size: Int = 120) {
            val w = resources.displayMetrics.widthPixels
            val h = resources.displayMetrics.heightPixels
            select(addKey(root, KeyConfig(type, name, w / 2f, h / 2f, size)))
        }
        val top = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            background = this@FloatingService.getDrawable(R.drawable.gm_panel)
            setPadding(dp(10), dp(8), dp(4), dp(2))
        }
        top.add(row(
            button("＋ PHÍM") { add("key", "?") },
            button("✥ WASD") { add("joy", "WASD", 260) },
            button("🖱 MOUSE") { add("free", "MOUSE") }
        ))
        top.add(row(
            button("✕ THOÁT") { closeConfig(); closeEditor() },
            button("💾 LƯU") { save(); toast("Đã lưu") },
            button("CHIA SẺ") { save(); copy(exportKeys()); toast("Đã sao chép cấu hình") },
            button("NHẬP") { importKeys() }
        ))
        root.addView(top, FrameLayout.LayoutParams(-2, -2,
            Gravity.TOP or Gravity.CENTER_HORIZONTAL).apply { topMargin = dp(8) })

        GameStore.mapping(this, gameId).filter { it.type != "macro" }.forEach { addKey(root, it) }

        top.isClickable = true
        var downX = 0f; var downY = 0f
        root.setOnTouchListener { _, e ->
            if (e.actionMasked == MotionEvent.ACTION_DOWN) {
                downX = e.x; downY = e.y; lastTool = e.getToolType(0)
            }
            if (e.actionMasked == MotionEvent.ACTION_UP && config == null &&
                abs(e.x - downX) < 10 && abs(e.y - downY) < 10) {
                val old = selected
                if (old != null && (old.tag as KeyConfig).let { it.type == "key" && it.keyCode == -1 }) {
                    removeTools(); root.removeView(old); selected = null
                }
                select(addKey(root, KeyConfig("key", "?", e.x - 60, e.y - 60, 120)))
            }
            true
        }

        wm.addView(root, params(-1, -1, 0))
        hideBars(root)
        raiseToolbar()
    }

    private fun addKey(root: FrameLayout, k: KeyConfig): TextView {
        if (k.type == "free") k.name = "MOUSE"
        val v = label(k.name)
        v.gravity = Gravity.CENTER
        v.background = getDrawable(if (k.type == "joy") R.drawable.joy_bg else R.drawable.chip_bg)
        v.tag = k
        v.x = k.x; v.y = k.y
        root.addView(v, FrameLayout.LayoutParams(k.size, k.size))
        drag(v, { v.x to v.y }, { nx, ny ->
            v.x = nx; v.y = ny; k.x = nx; k.y = ny
            if (selected === v) placeTools(v)
        }) {
            if (selected === v && k.keyCode == -1 && k.type == "key" &&
                lastTool == MotionEvent.TOOL_TYPE_MOUSE) assign(v, k, LMB)
            else select(v)
        }
        return v
    }

    private fun select(v: TextView) {
        selected?.let {
            val joy = (it.tag as KeyConfig).type == "joy"
            it.background = getDrawable(if (joy) R.drawable.joy_bg else R.drawable.chip_bg)
        }
        removeTools()
        selected = v
        v.background = getDrawable(
            if ((v.tag as KeyConfig).type == "joy") R.drawable.joy_selected else R.drawable.chip_selected)
        val k = v.tag as KeyConfig
        val root = editor ?: return
        val tools = row(
            button("✕") {
                closeConfig(); removeTools(); root.removeView(v); selected = null
            },
            button("⚙") { openKeyConfig(v, k) }
        )
        root.addView(tools, FrameLayout.LayoutParams(-2, -2))
        tools.isClickable = true
        chipTools = tools
        placeTools(v)
    }

    private fun placeTools(v: View) {
        val t = chipTools ?: return
        val k = v.tag as KeyConfig
        t.x = v.x + k.size / 2f - dp(40)
        t.y = if (v.y > dp(44)) v.y - dp(40) else v.y + k.size
    }

    private fun removeTools() {
        chipTools?.let { editor?.removeView(it) }
        chipTools = null
    }

    private fun keys(): List<KeyConfig> {
        val root = editor ?: return emptyList()
        return (0 until root.childCount).mapNotNull {
            val v = root.getChildAt(it)
            (v.tag as? KeyConfig)?.also { k -> k.x = v.x; k.y = v.y }
        }
    }

    private fun save() { if (editor != null) GameStore.saveMapping(this, gameId, keys()) }

    private fun exportKeys(): String {
        val a = JSONArray(); keys().forEach { a.put(it.toJson()) }; return a.toString()
    }

    private fun importKeys() {
        runCatching {
            val a = JSONArray(paste())
            val list = (0 until a.length()).map { KeyConfig.fromJson(a.getJSONObject(it)) }
            require(list.isNotEmpty())
            GameStore.saveMapping(this, gameId, list)
        }.onSuccess {
            removeView(editor); editor = null; selected = null; chipTools = null
            openEditor()
        }.onFailure { toast("Bộ nhớ tạm không có cấu hình") }
    }

    private fun closeEditor() {
        val root = editor ?: return
        save()
        removeView(root)
        editor = null; selected = null; chipTools = null
        sync()
    }

    // ============ KHÁC ============
    private fun removeView(v: View?) { v?.let { runCatching { wm.removeView(it) } } }

    private fun clipboard() = getSystemService(CLIPBOARD_SERVICE) as ClipboardManager
    private fun copy(s: String) { clipboard().setPrimaryClip(ClipData.newPlainText("tpc", s)) }
    private fun paste() = clipboard().primaryClip?.getItemAt(0)?.text?.toString() ?: ""
    private fun toast(s: String) = Toast.makeText(this, s, Toast.LENGTH_SHORT).show()

    override fun onDestroy() {
        watcher.shutdownNow()
        main.removeCallbacksAndMessages(null)
        toolbar?.let { removeView(it) }; toolbar = null
        stopEngine()
        removeView(picker); closeConfig(); closeEditor()
        cursor.hide()
        super.onDestroy()
    }

    private companion object {
        const val LMB = -101
        const val RMB = -102
        const val MMB = -103
    }
}
EOF

# ============ MAIN ACTIVITY ============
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
    private var player: android.media.MediaPlayer? = null
    private var soundOn = true

    private fun applySound() {
        val v = if (soundOn) 1f else 0f
        runCatching { player?.setVolume(v, v) }
    }

    private val listener = Shizuku.OnRequestPermissionResultListener { code, _ ->
        if (code == ShizukuHelper.REQ_CODE) refreshStatus()
    }

    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()

    private fun box(color: Int) = GradientDrawable().apply {
        orientation = GradientDrawable.Orientation.LEFT_RIGHT
        colors = intArrayOf(color, 0x440A5FD1)
        setCornerRadius(dp(18).toFloat())
        setStroke(dp(1), 0xAA1EA7FF.toInt())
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

        soundOn = getSharedPreferences("ui", MODE_PRIVATE).getBoolean("sound", true)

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
        toggle(permPage, "🔊 Âm thanh nền") {
            soundOn = it
            getSharedPreferences("ui", MODE_PRIVATE).edit().putBoolean("sound", it).apply()
            applySound()
        }.isChecked = soundOn

        // Trang 2: Game của tôi
        val gamePage = column()
        gamePage.addView(Button(this).apply {
            text = "➕ THÊM GAME (chọn từ app đã cài)"
            setTextColor(Color.WHITE); textSize = 15f
            background = box(0xEE0A5FD1.toInt())
            setOnClickListener { pickApp() }
        }, gap())
        gameList = column()
        gamePage.addView(gameList)

        // Trang 3: Thông tin
        val infoPage = column()
        infoPage.addView(label("🦊 TOOL MOUSE PRO\nNgười tạo: Hezpor\n\n" +
            "• Mapping phím chuột → chạm/vuốt Android\n" +
            "• Kết nối Bluetooth / USB / OTG / Shizuku\n" +
            "• Xoay 360°, free look\n" +
            "• Polling rate, độ nhạy, kiểu con trỏ\n\n" +
            "🛡 CHỐNG BAN (như GG Mouse Pro):\n" +
            "• Jitter tọa độ ±1px\n" +
            "• Lực nhấn (pressure) ngẫu nhiên\n" +
            "• Thời gian chạm lệch ngẫu nhiên 0-18ms\n" +
            "• Delay nhấn/nhả tự nhiên 0-12ms\n" +
            "• Pointer ID xoay vòng (không lặp mẫu)\n" +
            "• Miss nhẹ 1-2% giống tay người thật", 15f))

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
            setShadowLayer(16f, 0f, 0f, 0xFF1EA7FF.toInt())
            gravity = Gravity.CENTER; setPadding(0, dp(6), 0, dp(10))
        })

        val tabs = mutableListOf<TextView>()
        fun show(index: Int) {
            pages.forEachIndexed { n, p -> p.visibility = if (n == index) View.VISIBLE else View.GONE }
            tabs.forEachIndexed { n, t ->
                t.background = box(if (n == index) 0xEE0A5FD1.toInt() else 0x77000000)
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

    // ============ VIDEO FULL MÀN HÌNH ============
    private fun setupVideo(root: FrameLayout): VideoView? {
        val bgId = resources.getIdentifier("bg", "raw", packageName)
        if (bgId == 0) return null
        val vv = VideoView(this)
        if (Build.VERSION.SDK_INT >= 26) vv.setAudioFocusRequest(AudioManager.AUDIOFOCUS_NONE)
        vv.setOnPreparedListener { mp ->
            mp.isLooping = true
            player = mp
            applySound()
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

        var shown = apps
        val adapter = object : BaseAdapter() {
            override fun getCount() = shown.size
            override fun getItem(pos: Int) = shown[pos]
            override fun getItemId(pos: Int) = pos.toLong()
            override fun getView(pos: Int, old: View?, parent: android.view.ViewGroup): View {
                val row = LinearLayout(this@MainActivity).apply {
                    gravity = Gravity.CENTER_VERTICAL
                    setPadding(dp(8), dp(8), dp(8), dp(8))
                }
                row.addView(ImageView(this@MainActivity).apply {
                    setImageDrawable(shown[pos].loadIcon(pm))
                }, LinearLayout.LayoutParams(dp(40), dp(40)).apply { marginEnd = dp(12) })
                row.addView(label(shown[pos].loadLabel(pm).toString(), 15f))
                return row
            }
        }
        val search = EditText(this).apply {
            hint = "🔍 Tìm game…"; setSingleLine()
            setTextColor(Color.WHITE); setHintTextColor(0x99FFFFFF.toInt())
            imeOptions = android.view.inputmethod.EditorInfo.IME_FLAG_NO_EXTRACT_UI
            background = box(0x88000000.toInt())
            setPadding(dp(16), dp(10), dp(16), dp(10))
        }
        val listView = ListView(this).apply { this.adapter = adapter }
        val layout = column().apply {
            setPadding(dp(14), dp(14), dp(14), dp(14))
            background = ContextCompat.getDrawable(this@MainActivity,
                resources.getIdentifier("gm_panel", "drawable", packageName))
            addView(search, gap())
            addView(listView, LinearLayout.LayoutParams(-1, 0, 1f))
        }
        val dialog = AlertDialog.Builder(this).setView(layout).create()
        dialog.window?.setBackgroundDrawableResource(android.R.color.transparent)
        search.addTextChangedListener(object : android.text.TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) {}
            override fun onTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) {}
            override fun afterTextChanged(s: android.text.Editable?) {
                val q = s.toString().trim()
                shown = apps.filter { it.loadLabel(pm).toString().contains(q, ignoreCase = true) }
                adapter.notifyDataSetChanged()
            }
        })
        listView.setOnItemClickListener { _, _, pos, _ ->
            val name = shown[pos].loadLabel(pm).toString()
            val pkg = shown[pos].activityInfo.packageName
            if (GameStore.list(this).any { it.packageName == pkg }) {
                toast("Game này đã có trong danh sách")
            } else {
                GameStore.add(this, name, pkg)
                refreshGames(); toast("Đã thêm: $name"); dialog.dismiss()
            }
        }
        dialog.show()
        dialog.window?.setLayout(dp(420), (resources.displayMetrics.heightPixels * 0.9f).toInt())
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
            row.gravity = Gravity.CENTER_VERTICAL
            row.addView(ImageView(this).apply {
                runCatching { setImageDrawable(packageManager.getApplicationIcon(g.packageName)) }
            }, LinearLayout.LayoutParams(dp(40), dp(40)).apply { marginEnd = dp(12) })
            row.addView(label(g.name, 15f), LinearLayout.LayoutParams(0, -2, 1f))
            row.addView(Button(this).apply {
                text = "▶ CHƠI"; textSize = 13f; setTextColor(Color.WHITE)
                background = box(0xEE0A5FD1.toInt())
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
        if (!ShizukuHelper.hasPermission()) toast("Chưa có quyền Shizuku: phím và chuột sẽ không chạy")
        ContextCompat.startForegroundService(this,
            Intent(this, com.toolmousepcm.service.FloatingService::class.java).putExtra("gameId", g.id))
        packageManager.getLaunchIntentForPackage(g.packageName)?.let { startActivity(it) }
    }

    override fun onPause() {
        video?.pause()
        super.onPause()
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

rm -f $J/macro/Macro.kt $J/macro/MacroRunner.kt $J/GameActivity.kt $J/MacroActivity.kt \
      $J/service/TouchAccessibility.kt $R/xml/accessibility_service_config.xml
echo "✅ Xong v10 — Anti-Ban GG Mouse Pro edition!"


# ============ CHỨC NĂNG THÊM ============
# Chạy SAU script v10
set -euo pipefail
J=app/src/main/java/com/toolmousepcm

cat > $J/ToolPages.kt << 'EOF'
package com.toolmousepcm

import android.app.AlertDialog
import android.graphics.Color
import android.os.Handler
import android.os.Looper
import android.view.View
import android.widget.*
import androidx.appcompat.app.AppCompatActivity
import com.toolmousepcm.data.GameStore
import com.toolmousepcm.permission.ShizukuHelper
import com.toolmousepcm.service.InputHelper
import org.json.JSONObject
import kotlin.concurrent.thread

private val ui = Handler(Looper.getMainLooper())
private var revert: Runnable? = null

private fun AppCompatActivity.say(s: String) = Toast.makeText(this, s, Toast.LENGTH_SHORT).show()

private fun AppCompatActivity.sh(cmd: String, done: String = "Đã áp dụng") {
    if (!ShizukuHelper.hasPermission()) { say("Cần cấp quyền Shizuku"); return }
    val app = applicationContext
    thread {
        val out = InputHelper.output("{ $cmd ; } 2>&1")?.trim()
        ui.post {
            val msg = if (out == null) "Lệnh lỗi" else if (out.isEmpty()) done else out.take(200)
            Toast.makeText(app, msg, Toast.LENGTH_LONG).show()
        }
    }
}

private fun LinearLayout.title(t: String) = addView(TextView(context).apply {
    text = t; textSize = 15f; setTextColor(0xFF1EA7FF.toInt()); setPadding(0, 24, 0, 8)
})

private fun LinearLayout.btn(t: String, f: () -> Unit) = addView(Button(context).apply {
    text = t; setOnClickListener { f() }
})

private fun LinearLayout.line(vararg items: Pair<String, () -> Unit>) =
    addView(LinearLayout(context).apply {
        items.forEach { (t, f) ->
            addView(Button(context).apply { text = t; setOnClickListener { f() } },
                LinearLayout.LayoutParams(0, -2, 1f))
        }
    })

private fun LinearLayout.input(h: String) = EditText(context).apply {
    hint = h; setTextColor(Color.WHITE); setHintTextColor(Color.GRAY)
    imeOptions = android.view.inputmethod.EditorInfo.IME_FLAG_NO_EXTRACT_UI
}.also { addView(it) }

private fun AppCompatActivity.page(f: LinearLayout.() -> Unit) =
    LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; f() }

private fun hz(v: Int) =
    "settings put system peak_refresh_rate $v.0; settings put system min_refresh_rate $v.0"
private const val HZ_AUTO =
    "settings delete system peak_refresh_rate; settings delete system min_refresh_rate"

private fun anim(v: String) = listOf("window_animation_scale", "transition_animation_scale",
    "animator_duration_scale").joinToString("; ") { "settings put global $it $v" }

private const val BOOST = "cmd power set-fixed-performance-mode-enabled true"
private const val NORMAL = "cmd power set-fixed-performance-mode-enabled false"

private fun AppCompatActivity.perfPage() = page {
    title("OPTIMIZER")
    btn("🚀 KÍCH HOẠT") { sh("$BOOST; ${anim("0.5")}; am kill-all") }
    btn("↩ Mặc định (tắt hết)") {
        sh("$NORMAL; ${anim("1")}; $HZ_AUTO; service call SurfaceFlinger 1008 i32 0 >/dev/null; cmd thermalservice reset")
    }
    title("TẦN SỐ QUÉT (Hz)")
    line("60" to { sh(hz(60)) }, "90" to { sh(hz(90)) }, "120" to { sh(hz(120)) }, "144" to { sh(hz(144)) })
    btn("Tự động") { sh(HZ_AUTO) }
    title("HIỆU NĂNG (máy sẽ nóng hơn)")
    line("High Perf BẬT" to { sh(BOOST) }, "TẮT" to { sh(NORMAL) })
    line("Ép GPU BẬT" to { sh("service call SurfaceFlinger 1008 i32 1 >/dev/null") },
        "TẮT" to { sh("service call SurfaceFlinger 1008 i32 0 >/dev/            "TẮT" to { sh("service call SurfaceFlinger 1008 i32 0 >/dev/
EOF
rm -f app/src/main/java/com/toolmousepcm/ToolPages.ktEOF
rm -f app/src/main/java/com/toolmousepcm/ToolPages.kt
# ================= HEZFOX PCM: DÁN NỐI VÀO CUỐI FILE CŨ =================
cat > app/src/main/java/com/toolmousepcm/ToolsActivity.kt << 'EOF'
package com.toolmousepcm

import android.graphics.Color
import android.os.*
import android.widget.*
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import com.toolmousepcm.data.GameStore
import com.toolmousepcm.permission.ShizukuHelper
import com.toolmousepcm.service.InputHelper
import org.json.JSONObject
import kotlin.concurrent.thread

class ToolsActivity : AppCompatActivity() {
    private lateinit var page: LinearLayout
    private val main = Handler(Looper.getMainLooper())

    private fun toast(s: String) = Toast.makeText(this, s, Toast.LENGTH_SHORT).show()
    private fun show(s: String) {
        AlertDialog.Builder(this).setMessage(s.ifBlank { "Đã chạy" }).setPositiveButton("OK", null).show()
    }
    private fun sh(cmd: String, done: (String) -> Unit = { toast(it.ifBlank { "Đã áp dụng" }.take(200)) }) {
        if (!ShizukuHelper.hasPermission()) { toast("Cần cấp quyền Shizuku"); return }
        thread {
            val out = InputHelper.output("{ $cmd\n} 2>&1")
            main.post { done(out?.trim() ?: "Lỗi khi chạy lệnh") }
        }
    }
    private fun games(f: (String) -> String) {
        val c = GameStore.list(this).joinToString("; ") { f(it.packageName) }
        if (c.isEmpty()) toast("Hãy thêm game ở mục Game trước") else sh(c)
    }
    private fun title(t: String) = page.addView(TextView(this).apply {
        text = t; textSize = 16f; setTextColor(0xFF1EA7FF.toInt()); setPadding(0, 32, 0, 8)
    })
    private fun buttons(vararg items: Pair<String, () -> Unit>) {
        val row = LinearLayout(this)
        items.forEach { (n, a) ->
            row.addView(Button(this).apply { text = n; setOnClickListener { a() } },
                LinearLayout.LayoutParams(0, -2, 1f))
        }
        page.addView(row)
    }
    private fun field(h: String, lines: Int = 1) = EditText(this).apply {
        hint = h; setTextColor(Color.WHITE); setHintTextColor(Color.GRAY)
        minLines = lines; page.addView(this)
    }
    private fun slider(name: String, key: String, max: Int, def: Int) {
        val p = getSharedPreferences("mouse", MODE_PRIVATE)
        val t = TextView(this).apply { setTextColor(Color.WHITE); text = "$name: ${p.getInt(key, def)}" }
        page.addView(t)
        page.addView(SeekBar(this).apply {
            this.max = max; progress = p.getInt(key, def)
            setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
                override fun onProgressChanged(s: SeekBar, v: Int, user: Boolean) {
                    t.text = "$name: $v"; p.edit().putInt(key, v).apply()
                }
                override fun onStartTrackingTouch(s: SeekBar) {}
                override fun onStopTrackingTouch(s: SeekBar) {}
            })
        })
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        page = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(64, 24, 64, 64) }
        setContentView(ScrollView(this).apply { setBackgroundColor(0xFF07111F.toInt()); addView(page) })
        when (intent.getIntExtra("tab", 0)) {
            0 -> optimizer()
            1 -> mousePage()
            2 -> screenPage()
            else -> modulePage()
        }
    }

    // ===== OPTIMIZER: FIX LAG, TĂNG HIỆU NĂNG =====
    private fun anim(v: String) = listOf("window_animation_scale", "transition_animation_scale",
        "animator_duration_scale").joinToString("; ") { "settings put global $it $v" }
    private fun perf(on: Boolean) = "cmd power set-fixed-performance-mode-enabled $on"
    private fun dns(h: String) = sh("settings put global private_dns_specifier $h; " +
        "settings put global private_dns_mode hostname")

    private fun optimizer() {
        title("HỒ SƠ CÓ SẴN")
        buttons("TIẾT KIỆM PIN" to { sh("${perf(false)}; settings put global low_power 1; ${anim("1.0")}") },
            "CÂN BẰNG" to { sh("${perf(false)}; settings put global low_power 0; ${anim("0.5")}") },
            "TỐI ĐA" to { sh("${perf(true)}; settings put global low_power 0; ${anim("0.5")}; am kill-all") })
        title("GIẢM LAG")
        buttons("DỌN RAM" to { sh("am kill-all") }, "DỌN CACHE" to { sh("pm trim-caches 999G") })
        buttons("ÉP GPU RENDER" to { sh("service call SurfaceFlinger 1008 i32 1") },
            "TẮT ÉP GPU" to { sh("service call SurfaceFlinger 1008 i32 0") })
        title("BỎ BÓP XUNG NHIỆT (máy sẽ nóng hơn, không nên chơi lâu)")
        buttons("BẬT" to { sh("cmd thermalservice override-status 0") },
            "TRẢ LẠI" to { sh("cmd thermalservice reset") })
        title("GAME MODE (game đã thêm)")
        buttons("HIỆU NĂNG" to { games { "cmd game mode performance $it" } },
            "CHUẨN" to { games { "cmd game mode standard $it" } })
        title("MẠNG (DNS)")
        buttons("CLOUDFLARE" to { dns("one.one.one.one") }, "GOOGLE" to { dns("dns.google") },
            "TỰ ĐỘNG" to { sh("settings put global private_dns_mode opportunistic") })
        title("KHÔI PHỤC")
        buttons("MẶC ĐỊNH TẤT CẢ" to { sh("${perf(false)}; ${anim("1.0")}; " +
            "service call SurfaceFlinger 1008 i32 0; cmd thermalservice reset; " +
            "settings put global low_power 0; settings put global private_dns_mode opportunistic") })
    }

    // ===== TOOL CHUỘT =====
    private fun mousePage() {
        title("TỐC ĐỘ CON TRỎ HỆ THỐNG")
        buttons("-3" to { sh("settings put system pointer_speed -3") },
            "0" to { sh("settings put system pointer_speed 0") },
            "3" to { sh("settings put system pointer_speed 3") },
            "7" to { sh("settings put system pointer_speed 7") })
        title("ĐỘ NHẠY KHI CHƠI (100 = chuẩn)")
        slider("Nhạy X", "sx", 1000, 100); slider("Nhạy Y", "sy", 1000, 100)
        title("HZ CHUỘT")
        val p = getSharedPreferences("mouse", MODE_PRIVATE)
        fun hz(v: Int) { p.edit().putInt("hz", v).apply(); toast("Đã lưu") }
        buttons("250" to { hz(250) }, "500" to { hz(500) }, "1000" to { hz(1000) }, "TỐI ĐA" to { hz(0) })
        title("BỘ LỌC KÉO TÂM")
        slider("Làm mượt (%)", "smooth", 90, 0)
        slider("Gia tốc (%)", "accel", 200, 0)
        slider("Lọc rung nhỏ", "dead", 50, 0)
        slider("Nắn đường thẳng (%)", "snap", 60, 0)
    }

    // ===== BUFF MÀN =====
    private fun apply(cmd: String) = sh(cmd) {
        val revert = Runnable { sh("wm size reset; wm density reset") {} }
        main.postDelayed(revert, 10000)
        val d = AlertDialog.Builder(this).setMessage("Giữ cấu hình này? Tự khôi phục sau 10 giây.")
            .setPositiveButton("GIỮ") { _, _ -> main.removeCallbacks(revert) }
            .setNegativeButton("TRẢ LẠI") { _, _ -> main.removeCallbacks(revert); revert.run() }
            .setCancelable(false).show()
        main.postDelayed({ if (!isDestroyed) d.dismiss() }, 10000)
    }
    private fun scale(pc: Int) = sh("wm size; wm density") { out ->
        val s = Regex("Physical size: (\\d+)x(\\d+)").find(out)
        val d = Regex("Physical density: (\\d+)").find(out)
        if (s == null || d == null) toast("Không đọc được màn hình")
        else apply("wm size ${s.groupValues[1].toInt() * pc / 100}x${s.groupValues[2].toInt() * pc / 100}; " +
            "wm density ${d.groupValues[1].toInt() * pc / 100}")
    }
    private fun custom(w: Int, h: Int, d: Int) {
        if (w in 480..4000 && h in 480..4000 && d in 160..640) apply("wm size ${w}x$h; wm density $d")
        else toast("Rộng/cao 480–4000, DPI 160–640")
    }
    private fun rate(v: Int) = sh("settings put system peak_refresh_rate $v.0; " +
        "settings put system min_refresh_rate $v.0")

    private fun screenPage() {
        title("ĐỘ PHÂN GIẢI + DPI")
        val info = TextView(this).apply { setTextColor(Color.WHITE) }
        page.addView(info)
        sh("wm size; wm density") { info.text = it }
        buttons("85%" to { scale(85) }, "75%" to { scale(75) }, "60%" to { scale(60) },
            "GỐC" to { sh("wm size reset; wm density reset") })
        val p = getSharedPreferences("screen", MODE_PRIVATE)
        val f = listOf("Chiều rộng", "Chiều cao", "DPI").map { n ->
            field(n).apply { inputType = 2; setText(p.getString(n, "")) }
        }
        fun num(i: Int) = f[i].text.toString().toIntOrNull() ?: 0
        buttons("ÁP DỤNG" to { custom(num(0), num(1), num(2)) }, "LƯU CẤU HÌNH" to {
            p.edit().putString("Chiều rộng", f[0].text.toString())
                .putString("Chiều cao", f[1].text.toString()).putString("DPI", f[2].text.toString()).apply()
            toast("Đã lưu")
        })
        title("TẦN SỐ QUÉT")
        buttons("60" to { rate(60) }, "90" to { rate(90) }, "120" to { rate(120) },
            "TỰ ĐỘNG" to { sh("settings delete system peak_refresh_rate; settings delete system min_refresh_rate") })
        title("ĐỒ HỌA GAME (mở lại game để có tác dụng)")
        buttons("RENDER 70%" to { games { "cmd game set --downscale 0.7 $it" } },
            "RENDER 90%" to { games { "cmd game set --downscale 0.9 $it" } },
            "MẶC ĐỊNH" to { games { "cmd game reset $it" } })
        buttons("60 FPS" to { games { "cmd game set --fps 60 $it" } },
            "120 FPS" to { games { "cmd game set --fps 120 $it" } })
        buttons("BẬT ANGLE" to { sh("settings put global angle_gl_driver_all_angle 1") },
            "TẮT ANGLE" to { sh("settings delete global angle_gl_driver_all_angle") })
    }

    // ===== MODULE: DÁN LỆNH (Shizuku / Brevent) =====
    private fun modulePage() {
        val p = getSharedPreferences("modules", MODE_PRIVATE)
        title("THÊM MODULE")
        val name = field("Tên module")
        val code = field("Dán lệnh vào đây, mỗi dòng một lệnh", 4)
        fun run(s: String) = sh(s.lines().joinToString("\n") { it.trim().removePrefix("adb shell ") }) { show(it) }
        buttons("CHẠY THỬ" to { if (code.text.isNotBlank()) run(code.text.toString()) }, "LƯU" to {
            val n = name.text.toString().trim()
            if (n.isEmpty() || code.text.isBlank()) toast("Nhập tên và lệnh")
            else { p.edit().putString(n, code.text.toString()).apply(); recreate() }
        })
        title("MODULE ĐÃ LƯU")
        p.all.keys.sorted().forEach { n ->
            val s = p.getString(n, "") ?: ""
            buttons("▶ $n" to { run(s) }, "SỬA" to { name.setText(n); code.setText(s) },
                "XÓA" to { p.edit().remove(n).apply(); recreate() })
        }
    }
}
EOF

python3 - << 'EOF'
import re, pathlib
base = pathlib.Path("app/src/main")
J = base / "java/com/toolmousepcm"

def edit(path, old, new, regex=False):
    s = path.read_text()
    r = re.sub(old, lambda m: new, s, flags=re.S) if regex else s.replace(old, new)
    if r == s: print("::warning::Không tìm thấy đoạn cần sửa trong", path.name)
    path.write_text(r)

main, mani = J / "MainActivity.kt", base / "AndroidManifest.xml"
items = ["⚡ Optimizer", "🖱 Tool Chuột", "📱 Buff Màn", "🧩 Module"]
tabs = "".join(
    f'        menu.addView(label("{n}", 15f).apply {{ setPadding(dp(14), dp(10), dp(14), dp(10)); '
    f'background = box(0x77000000); setOnClickListener {{ startActivity(Intent(this@MainActivity, '
    f'ToolsActivity::class.java).putExtra("tab", {i})) }} }}, gap())\n' for i, n in enumerate(items))
edit(main, "        show(0)\n", tabs + "        show(0)\n")
edit(mani, "</application>", '<activity android:name=".ToolsActivity" android:exported="false" '
     'android:configChanges="orientation|screenSize|screenLayout|smallestScreenSize|density"/>\n    </application>')
edit(mani, 'smallestScreenSize"\n', 'smallestScreenSize|density"\n')

# Bộ lọc kéo tâm
eng = J / "service/InputEngine.kt"
edit(eng, "        var dx = e.x; var dy = e.y\n        for (i in 0 until e.historySize) { dx += e.getHistoricalX(i); dy += e.getHistoricalY(i) }\n        val s =",
"""        var dx = e.x; var dy = e.y
        for (i in 0 until e.historySize) { dx += e.getHistoricalX(i); dy += e.getHistoricalY(i) }
        val len = hypot(dx, dy)
        if (len < prefs.getInt("dead", 0) / 10f) return
        val snap = prefs.getInt("snap", 0) / 100f
        if (kotlin.math.abs(dy) < kotlin.math.abs(dx) * snap) dy = 0f
        else if (kotlin.math.abs(dx) < kotlin.math.abs(dy) * snap) dx = 0f
        val gain = 1f + prefs.getInt("accel", 0) / 100f * (len / 30f).coerceAtMost(1f)
        val a = prefs.getInt("smooth", 0) / 100f
        fx = fx * a + dx * gain * (1f - a); fy = fy * a + dy * gain * (1f - a)
        dx = fx; dy = fy
        val s =""")
edit(eng, "    private var fast = false\n", "    private var fast = false\n    private var fx = 0f; private var fy = 0f\n")

# Xóa phần và tên liên quan GG Mouse Pro
edit(J / "service/FloatingService.kt",
     r"\n        // ===== ANTI-BAN =====.*?\n    \}\n(?=\n    // =+ CÀI ĐẶT TỪNG NÚT)", "\n    }\n", True)
edit(main, r'\\n\\n" \+\s*"🛡.*?người thật"', '"', True)
for f in base.rglob("*"):
    if f.suffix in (".kt", ".xml"):
        s = f.read_text()
        r = re.sub(r"[^\n]*GG Mouse[^\n]*\n", "", s)
        r = r.replace("Tool Mouse Pro", "Hezfox PCM").replace("TOOL MOUSE PRO", "HEZFOX PCM")
        if r != s: f.write_text(r)
EOF
echo "✅ Hezfox PCM đã sẵn sàng"
# ============ HEZFOX GIAO DIỆN GAMING: DÁN NỐI VÀO CUỐI FILE ============
cat > app/src/main/java/com/toolmousepcm/HezPages.kt << 'EOF'
package com.toolmousepcm

import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.*
import android.view.Gravity
import android.view.View
import android.widget.*
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.appcompat.widget.SwitchCompat
import com.toolmousepcm.data.GameStore
import com.toolmousepcm.permission.ShizukuHelper
import com.toolmousepcm.service.InputHelper
import kotlin.concurrent.thread

class HezPages(private val a: AppCompatActivity) {
    private val cyan = 0xFF00C8FF.toInt()
    private val main = Handler(Looper.getMainLooper())
    private val p = a.getSharedPreferences("hez", 0)

    init {
        a.getSharedPreferences("mouse", 0).edit()
            .remove("smooth").remove("accel").remove("dead").remove("snap").apply()
    }

    private fun dp(v: Int) = (v * a.resources.displayMetrics.density).toInt()
    private fun toast(s: String) = Toast.makeText(a, s, Toast.LENGTH_SHORT).show()
    private fun sh(cmd: String, done: (String) -> Unit = { toast(it.ifBlank { "Đã áp dụng ⚡" }.take(200)) }): Boolean {
        if (!ShizukuHelper.hasPermission()) { toast("Cần cấp quyền Shizuku"); return false }
        thread {
            val out = InputHelper.output("{ $cmd\n} 2>&1")
            main.post { done(out?.trim() ?: "Lỗi khi chạy lệnh") }
        }
        return true
    }

    private fun bg(c1: Int, c2: Int, r: Int = 14) = GradientDrawable(
        GradientDrawable.Orientation.LEFT_RIGHT, intArrayOf(c1, c2)).apply {
        cornerRadius = dp(r).toFloat(); setStroke(dp(1), 0x9900C8FF.toInt())
    }
    private fun text(t: String, size: Float = 13f, color: Int = Color.WHITE) = TextView(a).apply {
        text = t; textSize = size; setTextColor(color)
    }
    private fun column() = LinearLayout(a).apply { orientation = LinearLayout.VERTICAL }
    private fun LinearLayout.put(v: View) =
        addView(v, LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = dp(8) })

    private fun card(page: LinearLayout, title: String) = column().apply {
        background = bg(0xCC071226.toInt(), 0x990A2A55.toInt(), 18)
        setPadding(dp(14), dp(12), dp(14), dp(8))
        put(text("▍ $title", 15f, cyan).apply {
            typeface = Typeface.DEFAULT_BOLD; letterSpacing = 0.08f
            setShadowLayer(14f, 0f, 0f, cyan)
        })
        page.put(this)
    }

    private fun chips(box: LinearLayout, names: List<String>, sel: Int = -1, onPick: (Int) -> Unit) {
        val row = LinearLayout(a)
        val views = mutableListOf<TextView>()
        fun paint(s: Int) = views.forEachIndexed { i, v ->
            v.background = if (i == s) bg(0xFF00C8FF.toInt(), 0xFF0066FF.toInt())
                else bg(0xCC0D1B36.toInt(), 0xCC102A50.toInt())
        }
        names.forEachIndexed { i, n ->
            val v = text(n, 12f).apply {
                gravity = Gravity.CENTER; typeface = Typeface.DEFAULT_BOLD
                setPadding(dp(4), dp(12), dp(4), dp(12))
                setOnClickListener { paint(i); onPick(i) }
            }
            views.add(v)
            row.addView(v, LinearLayout.LayoutParams(0, -1, 1f).apply { marginEnd = dp(6) })
        }
        paint(sel); box.put(row)
    }

    private fun toggle(box: LinearLayout, title: String, desc: String, key: String, on: String, off: String) {
        val s = SwitchCompat(a).apply {
            text = "$title\n$desc"; textSize = 13f; setTextColor(Color.WHITE)
            isChecked = p.getBoolean(key, false)
            background = bg(0x99000000.toInt(), 0x440A5FD1)
            setPadding(dp(12), dp(8), dp(12), dp(8))
        }
        s.setOnClickListener {
            if (sh(if (s.isChecked) on else off)) p.edit().putBoolean(key, s.isChecked).apply()
            else s.isChecked = !s.isChecked
        }
        box.put(s)
    }

    private fun field(box: LinearLayout, h: String, lines: Int = 1) = EditText(a).apply {
        hint = h; textSize = 14f; setTextColor(Color.WHITE); setHintTextColor(0x88FFFFFF.toInt())
        minLines = lines; background = bg(0xCC000000.toInt(), 0x88001833.toInt(), 10)
        setPadding(dp(12), dp(10), dp(12), dp(10))
        imeOptions = android.view.inputmethod.EditorInfo.IME_FLAG_NO_EXTRACT_UI
        box.put(this)
    }

    private fun anim(v: String) = listOf("window_animation_scale", "transition_animation_scale",
        "animator_duration_scale").joinToString("; ") { "settings put global $it $v" }
    private val perfOn = "cmd power set-fixed-performance-mode-enabled true"
    private val perfOff = "cmd power set-fixed-performance-mode-enabled false"
    private val hzAuto = "settings delete system peak_refresh_rate; settings delete system min_refresh_rate"

    // ================= OPTIMIZER =================
    fun optimizer(): LinearLayout {
        val page = column()
        card(page, "THIẾT BỊ").let { c ->
            val info = text("Bấm LÀM MỚI để xem thông tin máy")
            c.put(info)
            chips(c, listOf("⟳ LÀM MỚI")) {
                sh("getprop ro.product.model; getprop ro.soc.model; dumpsys battery | grep temperature") {
                    info.text = "📱 ${Build.MODEL} • Android ${Build.VERSION.RELEASE}\n$it (chia 10 = °C)"
                }
            }
        }
        card(page, "HỒ SƠ CÓ SẴN").let { c ->
            chips(c, listOf("🔋 TIẾT KIỆM\nMát hơn", "⚖ CÂN BẰNG\nVừa phải", "🚀 TỐI ĐA\nNóng hơn"),
                p.getInt("profile", -1)) { i ->
                val cmd = when (i) {
                    0 -> "$perfOff; settings put global low_power 1; ${anim("1.0")}"
                    1 -> "$perfOff; settings put global low_power 0; ${anim("0.5")}"
                    else -> "$perfOn; settings put global low_power 0; ${anim("0.5")}; am kill-all"
                }
                if (sh(cmd)) p.edit().putInt("profile", i).apply()
            }
        }
        card(page, "TỐI ƯU HIỆU NĂNG").let { c ->
            toggle(c, "⚡ High Performance", "Giữ xung ổn định, máy nóng hơn", "perf", perfOn, perfOff)
            toggle(c, "🎮 Ép GPU render", "Tắt HW Overlays, tốn pin hơn", "gpu",
                "service call SurfaceFlinger 1008 i32 1", "service call SurfaceFlinger 1008 i32 0")
            toggle(c, "✨ Giảm hoạt ảnh 0.5x", "Chuyển cảnh nhanh hơn", "anim", anim("0.5"), anim("1.0"))
            toggle(c, "🔥 Bỏ bóp xung nhiệt", "Cẩn thận: nguy cơ quá nhiệt", "thermal",
                "cmd thermalservice override-status 0", "cmd thermalservice reset")
        }
        card(page, "DỌN DẸP & MẠNG").let { c ->
            chips(c, listOf("🧹 DỌN RAM", "🗑 DỌN CACHE")) {
                sh(if (it == 0) "am kill-all" else "pm trim-caches 999G")
            }
            chips(c, listOf("DNS TỰ ĐỘNG", "CLOUDFLARE", "GOOGLE")) {
                sh(if (it == 0) "settings put global private_dns_mode opportunistic" else
                    "settings put global private_dns_specifier ${if (it == 1) "one.one.one.one" else "dns.google"}; " +
                    "settings put global private_dns_mode hostname")
            }
        }
        return page
    }

    // ================= BUFF MÀN =================
    private fun games(f: (String) -> String) {
        val sel = p.getString("game", "") ?: ""
        val list = GameStore.list(a).filter { sel.isEmpty() || it.packageName == sel }
        if (list.isEmpty()) toast("Hãy thêm game ở mục Game trước")
        else sh(list.joinToString("; ") { f(it.packageName) })
    }
    private fun keep(cmd: String) = sh(cmd) {
        val revert = Runnable { sh("wm size reset; wm density reset") {} }
        main.postDelayed(revert, 10000)
        val d = AlertDialog.Builder(a).setMessage("Giữ cấu hình này? Tự khôi phục sau 10 giây.")
            .setPositiveButton("GIỮ") { _, _ -> main.removeCallbacks(revert) }
            .setNegativeButton("TRẢ LẠI") { _, _ -> main.removeCallbacks(revert); revert.run() }
            .setCancelable(false).show()
        main.postDelayed({ if (!a.isDestroyed) d.dismiss() }, 10000)
    }
    private fun custom(w: Int, h: Int, d: Int) {
        if (w in 480..4000 && h in 480..4000 && d in 160..640) keep("wm size ${w}x$h; wm density $d")
        else toast("Rộng/cao 480–4000, DPI 160–640")
    }
    private fun scale(pc: Int) = sh("wm size; wm density") { out ->
        val s = Regex("Physical size: (\\d+)x(\\d+)").find(out)
        val d = Regex("Physical density: (\\d+)").find(out)
        if (s == null || d == null) toast("Không đọc được màn hình")
        else custom(s.groupValues[1].toInt() * pc / 100, s.groupValues[2].toInt() * pc / 100,
            d.groupValues[1].toInt() * pc / 100)
    }

    fun screen(): LinearLayout {
        val page = column()
        card(page, "ĐỒ HỌA RENDER").let { c ->
            val target = text("Game áp dụng: tất cả game đã thêm", 13f, cyan)
            p.edit().remove("game").apply()
            c.put(target)
            chips(c, listOf("🎮 CHỌN GAME")) {
                val list = GameStore.list(a)
                AlertDialog.Builder(a).setItems((listOf("Tất cả") + list.map { it.name }).toTypedArray()) { _, i ->
                    p.edit().putString("game", if (i == 0) "" else list[i - 1].packageName).apply()
                    target.text = "Game áp dụng: " + if (i == 0) "tất cả game đã thêm" else list[i - 1].name
                }.show()
            }
            c.put(text("Độ phân giải render"))
            val rates = listOf("0.8", "0.7", "0.6", "0.5")
            chips(c, listOf("GỐC", "80%", "70%", "60%", "50%")) { i ->
                games { if (i == 0) "cmd game reset $it" else "cmd game set --downscale ${rates[i - 1]} $it" }
            }
            c.put(text("Giới hạn FPS của game"))
            val fps = listOf(30, 45, 60, 90, 120)
            chips(c, fps.map { "$it" }) { i -> games { "cmd game set --fps ${fps[i]} $it" } }
            c.put(text("Chế độ game"))
            val modes = listOf("standard", "performance", "battery")
            chips(c, listOf("CHUẨN", "HIỆU NĂNG", "PIN")) { i -> games { "cmd game mode ${modes[i]} $it" } }
            toggle(c, "Render bằng ANGLE", "Một số app có thể lỗi", "angle",
                "settings put global angle_gl_driver_all_angle 1", "settings delete global angle_gl_driver_all_angle")
        }
        card(page, "TẦN SỐ QUÉT").let { c ->
            val hz = listOf(60, 90, 120, 144)
            chips(c, hz.map { "$it Hz" } + "AUTO") { i ->
                sh(if (i == 4) hzAuto else "settings put system peak_refresh_rate ${hz[i]}.0; " +
                    "settings put system min_refresh_rate ${hz[i]}.0")
            }
        }
        card(page, "PHÂN GIẢI & DPI").let { c ->
            val now = text("Bấm XEM HIỆN TẠI")
            c.put(now)
            chips(c, listOf("XEM HIỆN TẠI")) { sh("wm size; wm density") { now.text = it } }
            val f = listOf("Chiều rộng (px)", "Chiều cao (px)", "DPI (mật độ)").map {
                field(c, it).apply { inputType = 2 }
            }
            fun num(i: Int) = f[i].text.toString().toIntOrNull() ?: 0
            val pcs = listOf(100, 85, 75, 60)
            chips(c, pcs.map { "$it%" }) { scale(pcs[it]) }
            val saved = column()
            fun refresh() {
                saved.removeAllViews()
                val s = p.getStringSet("res", emptySet()) ?: emptySet()
                s.sorted().forEach { item ->
                    val v = item.split("x").mapNotNull { it.toIntOrNull() }
                    if (v.size == 3) chips(saved, listOf("▶ ${v[0]}×${v[1]} • ${v[2]} dpi", "SỬA", "XÓA")) { i ->
                        when (i) {
                            0 -> custom(v[0], v[1], v[2])
                            1 -> f.forEachIndexed { n, e -> e.setText("${v[n]}") }
                            else -> { p.edit().putStringSet("res", s - item).apply(); saved.post { refresh() } }
                        }
                    }
                }
            }
            chips(c, listOf("⚡ ÁP DỤNG", "💾 LƯU", "↩ GỐC")) { i ->
                when (i) {
                    0 -> custom(num(0), num(1), num(2))
                    1 -> if (num(0) > 0 && num(1) > 0 && num(2) > 0) {
                        val s = p.getStringSet("res", emptySet()) ?: emptySet()
                        p.edit().putStringSet("res", s + "${num(0)}x${num(1)}x${num(2)}").apply()
                        refresh()
                    } else toast("Nhập đủ 3 số")
                    else -> sh("wm size reset; wm density reset")
                }
            }
            c.put(saved); refresh()
        }
        return page
    }

    // ================= MODULE =================
    fun module(): LinearLayout {
        val page = column()
        val m = a.getSharedPreferences("modules", 0)
        fun run(s: String) {
            sh(s.lines().joinToString("\n") { it.trim().removePrefix("adb shell ") }) {
                AlertDialog.Builder(a).setMessage(it.ifBlank { "Đã chạy" }).setPositiveButton("OK", null).show()
            }
        }
        val c = card(page, "THÊM MODULE")
        val name = field(c, "Tên module")
        val code = field(c, "Dán lệnh shell / Brevent, mỗi dòng một lệnh", 3)
        val list = card(page, "MODULE ĐÃ LƯU")
        val items = column()
        fun refresh() {
            items.removeAllViews()
            m.all.keys.sorted().forEach { n ->
                val s = m.getString(n, "") ?: ""
                chips(items, listOf("▶ $n", "SỬA", "XÓA")) { i ->
                    when (i) {
                        0 -> run(s)
                        1 -> { name.setText(n); code.setText(s) }
                        else -> { m.edit().remove(n).apply(); items.post { refresh() } }
                    }
                }
            }
        }
        chips(c, listOf("▶ CHẠY THỬ", "💾 LƯU")) { i ->
            val n = name.text.toString().trim()
            val s = code.text.toString()
            if (s.isBlank()) toast("Chưa có lệnh")
            else if (i == 0) run(s)
            else if (n.isEmpty()) toast("Nhập tên module")
            else { m.edit().putString(n, s).apply(); refresh() }
        }
        list.put(items); refresh()
        return page
    }
}
EOF

python3 - << 'EOF'
import pathlib, sys
f = pathlib.Path("app/src/main/java/com/toolmousepcm/MainActivity.kt")
s = "".join(l for l in f.read_text().splitlines(True) if "ToolsActivity::class.java" not in l)
for old, new in [
    ("val pages = listOf(permPage, gamePage, infoPage)",
     "val hez = HezPages(this)\n        val pages = listOf(permPage, gamePage, infoPage, hez.optimizer(), hez.screen(), hez.module())"),
    ('"ℹ Thông tin")', '"ℹ Thông tin", "⚡ Optimizer", "📱 Buff Màn", "🧩 Module")')]:
    if old not in s: sys.exit("::error::Không tìm thấy: " + old)
    s = s.replace(old, new)
f.write_text(s)
EOF
echo "✅ Giao diện gaming đã sẵn sàng"
# ============ HEZFOX NÂNG CẤP: DÁN NỐI VÀO CUỐI FILE ============
cat > app/src/main/java/com/toolmousepcm/Press.kt << 'EOF'
package com.toolmousepcm

import android.view.MotionEvent
import android.view.View

// Hiệu ứng nhấn lún
fun View.press() = setOnTouchListener { v, e ->
    val s = when (e.actionMasked) {
        MotionEvent.ACTION_DOWN -> 0.93f
        MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> 1f
        else -> null
    }
    if (s != null) v.animate().scaleX(s).scaleY(s).setDuration(90).start()
    false
}
EOF

python3 - << 'EOF'
import pathlib, re, sys
base = pathlib.Path("app/src/main")
J = base / "java/com/toolmousepcm"

def patch(path, pairs):
    s = path.read_text()
    for old, new in pairs:
        if old not in s: sys.exit(f"::error::{path.name}: không tìm thấy {old}")
        s = s.replace(old, new)
    path.write_text(s)

# Giao diện nhỏ gọn
patch(J / "HezPages.kt", [
    ("setPadding(dp(4), dp(12), dp(4), dp(12))", "setPadding(dp(3), dp(7), dp(3), dp(7))"),
    ("text(n, 12f)", "text(n, 11f)"),
    ("setPadding(dp(14), dp(12), dp(14), dp(8))", "setPadding(dp(10), dp(8), dp(10), dp(4))"),
    ('text("▍ $title", 15f, cyan)', 'text("▍ $title", 13f, cyan)'),
    ("bottomMargin = dp(8) })", "bottomMargin = dp(5) })"),
    ("setOnClickListener { paint(i); onPick(i) }", "press(); setOnClickListener { paint(i); onPick(i) }"),
])
patch(J / "MainActivity.kt", [
    ("setPadding(dp(14), dp(10), dp(14), dp(10))", "setPadding(dp(12), dp(7), dp(12), dp(7))"),
    ("label(name, 15f)", "label(name, 13f)"),
    ("LinearLayout.LayoutParams(dp(72), dp(72))", "LinearLayout.LayoutParams(dp(52), dp(52))"),
    ("setPadding(dp(40), dp(16), dp(40), dp(16))", "setPadding(dp(24), dp(10), dp(24), dp(10))"),
    ("LinearLayout.LayoutParams(dp(170), -1)", "LinearLayout.LayoutParams(dp(142), -1)"),
    ("setPadding(dp(16), dp(14), dp(16), dp(14))", "setPadding(dp(14), dp(9), dp(14), dp(9))"),
    ("text = t; textSize = 15f; setTextColor", "text = t; textSize = 13f; setTextColor"),
    ("bottomMargin = dp(8) }", "bottomMargin = dp(5) }"),
    ("setOnClickListener { show(n) }", "press(); setOnClickListener { show(n) }"),
    ("p.visibility = if (n == index) View.VISIBLE else View.GONE }",
     "p.visibility = if (n == index) View.VISIBLE else View.GONE }\n"
     "            (content.parent as? ScrollView)?.scrollTo(0, 0)\n"
     "            pages[index].apply { alpha = 0f; translationX = 40f\n"
     "                animate().alpha(1f).translationX(0f).setDuration(180).start() }"),
])

# Cắm chuột/bàn phím, xoay máy không bị tải lại app
patch(base / "AndroidManifest.xml", [
    ('smallestScreenSize|density"', 'smallestScreenSize|density|keyboard|keyboardHidden|navigation|uiMode"')])

# Nút nổi mới: kéo mượt, hít cạnh, tự mờ, nhớ vị trí
button = '''        val lp = params(-2, -2, WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE)
        val pos = getSharedPreferences("float", MODE_PRIVATE)
        lp.x = pos.getInt("x", 0); lp.y = pos.getInt("y", 120)
        val slop = ViewConfiguration.get(this).scaledTouchSlop
        var glide: android.animation.ValueAnimator? = null
        val dim = Runnable { if (!expanded) fox.animate().alpha(0.45f).setDuration(400).start() }
        var sx = 0f; var sy = 0f; var ox = 0; var oy = 0; var moved = false
        fun update() { if (bar.isAttachedToWindow) wm.updateViewLayout(bar, lp) }
        fun inside() {
            val (w, h) = screenSize()
            lp.x = lp.x.coerceIn(0, maxOf(0, w - bar.width))
            lp.y = lp.y.coerceIn(0, maxOf(0, h - bar.height))
        }
        fun save() { pos.edit().putInt("x", lp.x).putInt("y", lp.y).apply() }
        fox.setOnTouchListener { v, e ->
            when (e.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    glide?.cancel(); main.removeCallbacks(dim)
                    v.animate().alpha(1f).scaleX(0.86f).scaleY(0.86f).setDuration(90).start()
                    sx = e.rawX; sy = e.rawY; ox = lp.x; oy = lp.y; moved = false
                }
                MotionEvent.ACTION_MOVE -> {
                    if (abs(e.rawX - sx) > slop || abs(e.rawY - sy) > slop) moved = true
                    if (moved) {
                        lp.x = ox + (e.rawX - sx).toInt(); lp.y = oy + (e.rawY - sy).toInt()
                        inside(); update()
                    }
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    v.animate().scaleX(1f).scaleY(1f).setDuration(160).start()
                    if (!moved && e.actionMasked == MotionEvent.ACTION_UP) {
                        expanded = !expanded
                        menu.visibility = if (expanded) View.VISIBLE else View.GONE
                        if (expanded) { menu.alpha = 0f; menu.animate().alpha(1f).setDuration(150).start() }
                        else { closeConfig(); closeEditor() }
                        bar.post { inside(); update() }
                    } else if (moved && !expanded) {
                        val w = screenSize().first
                        val end = if (lp.x + bar.width / 2 < w / 2) 0 else w - bar.width
                        glide = android.animation.ValueAnimator.ofInt(lp.x, end).apply {
                            duration = 220
                            interpolator = android.view.animation.DecelerateInterpolator()
                            addUpdateListener { lp.x = it.animatedValue as Int; update(); save() }
                            start()
                        }
                    }
                    save(); main.postDelayed(dim, 3000)
                }
            }
            true
        }
        wm.addView(bar, lp)
        main.postDelayed(dim, 3000)
        toolbar = bar
'''
rotate = '''    private fun screenSize(): Pair<Int, Int> {
        val m = android.util.DisplayMetrics()
        @Suppress("DEPRECATION") wm.defaultDisplay.getRealMetrics(m)
        return m.widthPixels to m.heightPixels
    }

    private var lastSize = 0 to 0

    // Xoay / gập máy: khởi động lại bộ chạm theo kích thước mới
    override fun onConfigurationChanged(c: android.content.res.Configuration) {
        super.onConfigurationChanged(c)
        val size = screenSize()
        if (size == lastSize) return
        lastSize = size
        stopEngine(); removeView(picker); picker = null; closeConfig(); closeEditor()
        toolbar?.let { bar ->
            val lp = bar.layoutParams as WindowManager.LayoutParams
            lp.x = lp.x.coerceIn(0, maxOf(0, size.first - bar.width))
            lp.y = lp.y.coerceIn(0, maxOf(0, size.second - bar.height))
            wm.updateViewLayout(bar, lp)
        }
        main.postDelayed({ sync() }, 400)
    }

'''
f = J / "service/FloatingService.kt"
s = f.read_text()
s, n = re.subn(r"        val lp = params\(-2, -2, WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE\)\n.*?        toolbar = bar\n",
               lambda m: button, s, flags=re.S)
if n != 1: sys.exit("::error::Không tìm thấy đoạn nút nổi")
f.write_text(s)
patch(f, [("    override fun onDestroy() {", rotate + "    override fun onDestroy() {")])
EOF
echo "✅ Nâng cấp xong"

# ============ HEZFOX CẢM ỨNG: DÁN NỐI VÀO CUỐI FILE ============
python3 - << 'EOF'
import pathlib, sys
J = pathlib.Path("app/src/main/java/com/toolmousepcm/service")

def patch(name, pairs):
    f = J / name
    s = f.read_text()
    for old, new in pairs:
        if old not in s: sys.exit(f"::error::{name}: không tìm thấy {old}")
        s = s.replace(old, new)
    f.write_text(s)

# Bỏ Tạm dừng/Bật, thu nhỏ nút cáo. Game chạy ngay, phím Y đổi chuột ẩn/hiện
patch("FloatingService.kt", [
    ('val pause = button("⏸ TẠM DỪNG") { setPaused(!paused) }\n        pauseButton = pause\n', ''),
    ('            pause,\n', ''),
    ('{ setPaused(true) }', '{ }'),
    ('LinearLayout.LayoutParams(dp(46), dp(46))', 'LinearLayout.LayoutParams(dp(32), dp(32))'),
    ('fox.setPadding(dp(4), dp(4), dp(4), dp(4))', 'fox.setPadding(dp(2), dp(2), dp(2), dp(2))'),
])

patch("InputEngine.kt", [
    # Nhận chuột ngay, không đợi gom theo khung hình
    ('if (focus) { hideBars(this); requestPointerCapture() } else reset()',
     'if (focus) {\n                    hideBars(this); requestPointerCapture()\n'
     '                    if (Build.VERSION.SDK_INT >= 31) requestUnbufferedDispatch(\n'
     '                        InputDevice.SOURCE_CLASS_TRACKBALL or InputDevice.SOURCE_CLASS_POINTER)\n'
     '                } else reset()'),
    ('h.postDelayed(flushTask, gap) }', 'h.postDelayed(flushTask, gap - (SystemClock.uptimeMillis() - lastFlush)) }'),
    ('prefs.getInt("hz", 500)', 'prefs.getInt("hz", 0)'),
    ('prefs.getInt("pressDelay", 15) + Random.nextLong(0, 10)', 'prefs.getInt("pressDelay", 8)'),
    # Chỉ làm mượt khi nhích nhỏ (đỡ rung), vẩy nhanh giữ nguyên
    ('val a = prefs.getInt("smooth", 0) / 100f', 'val a = if (len < 6f) 0.35f else 0f'),
])

# Bỏ rung tọa độ ngẫu nhiên làm tâm không đứng yên
patch("TouchInjector.kt", [
    ('private fun jitter(v: Float) = v + Random.nextInt(-1, 2).toFloat()',
     'private fun jitter(v: Float) = v'),
])
EOF
echo "✅ Cảm ứng đã tối ưu"
# ============ HEZFOX SỬA NÚT BẤM: DÁN NỐI VÀO CUỐI FILE ============
# Nút tròn, trong suốt hơn
oval() {
cat > app/src/main/res/drawable/$1.xml << XML
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="$2"/>
    <stroke android:width="1dp" android:color="$3"/>
</shape>
XML
}
oval chip_bg "#44000A20" "#881EA7FF"
oval chip_selected "#881E6BFF" "#FF1EA7FF"
oval joy_bg "#22000A20" "#661EA7FF"
oval joy_selected "#441E6BFF" "#CC1EA7FF"

python3 - << 'EOF'
import pathlib, sys
J = pathlib.Path("app/src/main/java/com/toolmousepcm/service")

def patch(name, pairs):
    f = J / name
    s = f.read_text()
    for old, new in pairs:
        if old not in s: sys.exit(f"::error::{name}: không tìm thấy {old}")
        s = s.replace(old, new)
    f.write_text(s)

patch("InputEngine.kt", [
    # Chuột trái/phải luôn là GIỮ: đè thì đè, thả thì thả
    ('k.opt.optInt("mode", 0)', 'mode(k)'),
    ('    private var lookDown = false\n',
     '    private var lookDown = false\n'
     '    private var fireX = 0f; private var fireY = 0f\n'
     '    private fun mode(k: KeyConfig) =\n'
     '        if (k.keyCode == -101 || k.keyCode == -102) 0 else k.opt.optInt("mode", 0)\n'),
    ('0 -> TouchInjector.down(id, cx(k), cy(k))',
     '0 -> {\n                if (k.keyCode == -101) { fireX = cx(k); fireY = cy(k) }\n'
     '                TouchInjector.down(id, cx(k), cy(k))\n            }'),
    # Đang đè chuột trái: di chuột kéo luôn ngón bắn để kéo tâm; chạm mép thì dùng ngón xoay
    ('        pendingX += dx * prefs.getInt("sx$s", def) / 100f\n        pendingY += dy * prefs.getInt("sy$s", def) / 100f\n',
     '        val moveX = dx * prefs.getInt("sx$s", def) / 100f\n'
     '        val moveY = dy * prefs.getInt("sy$s", def) / 100f\n'
     '        val fire = if (-101 in held) keys.indexOfFirst { it.keyCode == -101 && isButton(it) } else -1\n'
     '        if (fire >= 0) {\n'
     '            val nx = fireX + moveX; val ny = fireY + moveY\n'
     '            if (nx > screen.widthPixels * 0.04f && nx < screen.widthPixels * 0.96f &&\n'
     '                ny > screen.heightPixels * 0.04f && ny < screen.heightPixels * 0.96f) {\n'
     '                fireX = nx; fireY = ny\n'
     '                TouchInjector.move(pointer(fire), nx, ny)\n'
     '                return\n'
     '            }\n'
     '        }\n'
     '        pendingX += moveX\n        pendingY += moveY\n'),
    # Nút di chuyển không còn bị dính
    ('if (joyDown) { TouchInjector.up(0); joyDown = false }', 'TouchInjector.up(0); joyDown = false'),
])

patch("FloatingService.kt", [
    # Chỉnh kích thước nút di chuyển và nút bấm
    ('add(slider("Bán kính", 50, 400,',
     'add(slider("Kích thước nút", 100, 500, k.size) {\n'
     '                    resizeChip(chip, k, it); k.opt.put("radius", it * 3 / 4)\n'
     '                }.first)\n'
     '                add(slider("Bán kính", 50, 400,'),
    ('add(hotkeyRow("Phím / chuột", k.keyCode) { assign(chip, k, it) })',
     'add(hotkeyRow("Phím / chuột", k.keyCode) { assign(chip, k, it) })\n'
     '                add(slider("Kích thước nút", 50, 200, k.size) { resizeChip(chip, k, it) }.first)'),
    ('size: Int = 120) {', 'size: Int = 84) {'),
    ('KeyConfig("key", "?", e.x - 60, e.y - 60, 120)', 'KeyConfig("key", "?", e.x - 42, e.y - 42, 84)'),
    ('if (k.type == "free") k.name = "MOUSE"\n',
     'if (k.type == "free") k.name = "MOUSE"\n'
     '        if (k.type != "joy" && k.size == 120) { k.x += 18; k.y += 18; k.size = 84 }\n'),
    ('    private fun addKey(',
     '    private fun resizeChip(v: TextView, k: KeyConfig, s: Int) {\n'
     '        val d = (k.size - s) / 2f\n'
     '        k.x += d; k.y += d; k.size = s; v.x = k.x; v.y = k.y\n'
     '        v.layoutParams = v.layoutParams.apply { width = s; height = s }\n'
     '        if (selected === v) placeTools(v)\n'
     '    }\n\n'
     '    private fun addKey('),
])
EOF
echo "✅ Đã sửa nút bấm"

# ============ HEZFOX BỎ PHÍM Y: DÁN NỐI VÀO CUỐI FILE ============
python3 - << 'EOF'
import pathlib, sys
J = pathlib.Path("app/src/main/java/com/toolmousepcm/service")

def patch(name, pairs):
    f = J / name
    s = f.read_text()
    for old, new in pairs:
        if old not in s: sys.exit(f"::error::{name}: không tìm thấy {old}")
        s = s.replace(old, new)
    f.write_text(s)

patch("FloatingService.kt", [
    ('"toggleKey", KeyEvent.KEYCODE_Y)', '"toggleKey")'),
])

patch("InputEngine.kt", [
    ('prefs.getInt("toggleKey", KeyEvent.KEYCODE_Y)', 'prefs.getInt("toggleKey", -1)'),
    # Cho phép gán cả nút chuột làm phím ẩn/hiện
    ('if (!looking) { onPointer(e); return }',
     'if (!looking) {\n'
     '            val bit = when (prefs.getInt("toggleKey", -1)) {\n'
     '                -101 -> MotionEvent.BUTTON_PRIMARY\n'
     '                -102 -> MotionEvent.BUTTON_SECONDARY\n'
     '                -103 -> MotionEvent.BUTTON_TERTIARY\n'
     '                else -> 0\n'
     '            }\n'
     '            if (e.buttonState and bit != 0 && buttons and bit == 0) {\n'
     '                toggleLook(); buttons = e.buttonState; return\n'
     '            }\n'
     '            buttons = e.buttonState\n'
     '            onPointer(e); return\n'
     '        }'),
])
EOF
echo "✅ Đã bỏ phím Y mặc định"
# ============ HEZFOX ĐỔI VIDEO NỀN + CHỮ NEON ============
cat > app/src/main/java/com/toolmousepcm/Neon.kt << 'EOF'
package com.toolmousepcm

import android.content.Context
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.*
import kotlin.math.sin

object Neon {
    private fun prefs(c: Context) = c.getSharedPreferences("ui", Context.MODE_PRIVATE)

    // Bảng điều khiển trong tab Thông tin
    fun controls(c: Context, page: LinearLayout, pickVideo: () -> Unit, resetVideo: () -> Unit) {
        val p = prefs(c)
        val d = c.resources.displayMetrics.density
        fun dp(v: Int) = (v * d).toInt()
        fun shape(color: Int) = GradientDrawable().apply {
            setColor(color); cornerRadius = dp(10).toFloat(); setStroke(dp(1), 0x88FFFFFF.toInt())
        }
        fun add(v: View) = page.addView(v, LinearLayout.LayoutParams(-1, -2).apply { topMargin = dp(8) })
        fun title(t: String) = add(TextView(c).apply { text = t; textSize = 14f })
        fun chip(t: String, color: Int, f: () -> Unit) = TextView(c).apply {
            text = t; textSize = 12f; gravity = Gravity.CENTER; setTextColor(Color.WHITE)
            setShadowLayer(6f, 0f, 0f, Color.BLACK)
            background = shape(color); setPadding(dp(4), dp(9), dp(4), dp(9))
            setOnClickListener { f() }
        }
        fun row(items: List<View>) = add(LinearLayout(c).apply {
            items.forEach { addView(it, LinearLayout.LayoutParams(0, -2, 1f).apply { marginEnd = dp(5) }) }
        })
        fun slider(name: String, max: Int, key: String, def: Int): SeekBar {
            title(name)
            val s = SeekBar(c)
            s.max = max; s.progress = p.getInt(key, def)
            s.setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
                override fun onProgressChanged(b: SeekBar, v: Int, user: Boolean) {
                    p.edit().putInt(key, v).apply()
                }
                override fun onStartTrackingTouch(b: SeekBar) {}
                override fun onStopTrackingTouch(b: SeekBar) {}
            })
            add(s)
            return s
        }

        title("🎬 VIDEO NỀN")
        row(listOf(chip("CHỌN VIDEO", 0xCC0A5FD1.toInt(), pickVideo),
            chip("VIDEO GỐC", 0xCC333333.toInt(), resetVideo)))

        title("🌈 MÀU CHỮ NEON")
        val hue = slider("Kéo để chọn màu", 360, "neonHue", 195)
        row(listOf(0, 30, 55, 120, 195, 275, 320).map { h ->
            chip(" ", Color.HSVToColor(floatArrayOf(h.toFloat(), 0.9f, 1f))) { hue.progress = h }
        })

        title("✨ HIỆU ỨNG")
        row(listOf("TĨNH", "THỞ", "NHÁY", "CẦU VỒNG").mapIndexed { i, n ->
            chip(n, 0xCC102A50.toInt()) { p.edit().putInt("neonMode", i).apply() }
        })
        slider("Tốc độ hiệu ứng", 9, "neonSpeed", 4)
    }

    // Tô màu neon động cho chữ không có nền và các tab menu (tag = neon)
    fun start(root: View) {
        val p = prefs(root.context)
        val h = Handler(Looper.getMainLooper())
        fun paint(v: View, color: Int, glow: Float) {
            if (v is ViewGroup) {
                for (i in 0 until v.childCount) paint(v.getChildAt(i), color, glow)
            } else if (v is TextView && v !is Button && v !is EditText &&
                (v.background == null || v.tag == "neon")) {
                v.setTextColor(color)
                v.setShadowLayer(glow, 0f, 0f, color)
            }
        }
        val tick = object : Runnable {
            override fun run() {
                val speed = p.getInt("neonSpeed", 4) + 1
                val t = SystemClock.uptimeMillis() / 1000f * speed
                val mode = p.getInt("neonMode", 1)
                var hue = p.getInt("neonHue", 195).toFloat()
                var glow = 14f
                var value = 1f
                when (mode) {
                    1 -> glow = 14f + 10f * sin(t)
                    2 -> if (sin(t * 2f) < 0f) { glow = 2f; value = 0.55f } else glow = 20f
                    3 -> hue = (t * 30f) % 360f
                }
                paint(root, Color.HSVToColor(floatArrayOf(hue, 0.75f, value)), glow)
                h.postDelayed(this, 60)
            }
        }
        root.addOnAttachStateChangeListener(object : View.OnAttachStateChangeListener {
            override fun onViewAttachedToWindow(v: View) { h.removeCallbacks(tick); h.post(tick) }
            override fun onViewDetachedFromWindow(v: View) { h.removeCallbacks(tick) }
        })
        if (root.isAttachedToWindow) h.post(tick)
    }
}
EOF

python3 - << 'EOF'
import pathlib, sys
f = pathlib.Path("app/src/main/java/com/toolmousepcm/MainActivity.kt")
s = f.read_text()

def patch(old, new):
    global s
    if old not in s: sys.exit("::error::Không tìm thấy: " + old)
    s = s.replace(old, new, 1)

patch('    private var soundOn = true\n',
      '    private var soundOn = true\n\n'
      '    private val videoPicker = registerForActivityResult(\n'
      '        androidx.activity.result.contract.ActivityResultContracts.OpenDocument()) { uri ->\n'
      '        if (uri != null) {\n'
      '            runCatching { contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION) }\n'
      '            getSharedPreferences("ui", MODE_PRIVATE).edit().putString("video", uri.toString()).apply()\n'
      '            recreate()\n'
      '        }\n'
      '    }\n')

patch('        vv.setVideoURI(Uri.parse("android.resource://$packageName/$bgId"))\n',
      '        val ui = getSharedPreferences("ui", MODE_PRIVATE)\n'
      '        val original = Uri.parse("android.resource://$packageName/$bgId")\n'
      '        vv.setOnErrorListener { _, _, _ ->\n'
      '            if (ui.contains("video")) {\n'
      '                ui.edit().remove("video").apply()\n'
      '                toast("Không mở được video, đã dùng video gốc")\n'
      '                vv.setVideoURI(original)\n'
      '            }\n'
      '            true\n'
      '        }\n'
      '        vv.setVideoURI(ui.getString("video", null)?.let { Uri.parse(it) } ?: original)\n')

patch('        val hez = HezPages(this)\n',
      '        val hez = HezPages(this)\n'
      '        Neon.controls(this, infoPage, { videoPicker.launch(arrayOf("video/*")) }, {\n'
      '            getSharedPreferences("ui", MODE_PRIVATE).edit().remove("video").apply()\n'
      '            recreate()\n'
      '        })\n')

patch('tabs.add(tab); menu.addView(tab, gap())', 'tab.tag = "neon"; tabs.add(tab); menu.addView(tab, gap())')
patch('        setContentView(root)\n', '        setContentView(root)\n        Neon.start(root)\n')
f.write_text(s)
EOF
echo "✅ Đã thêm đổi video nền và chữ neon"


exit 0
# ============================================================
# HEZFOX FIRE-BUTTON REWRITE (GG Mouse Pro 3 style)
#  - Nút chuột trái/phải = HOLD thuần, ngón độc lập
#  - Kéo tâm mượt bằng EMA, không bao giờ bị ngón khác cắt ngang
#  - Không bao giờ "tự đè" / "ấn loạn" / "kẹt"
# ============================================================

python3 - << 'EOF'
import pathlib, sys
J = pathlib.Path("app/src/main/java/com/toolmousepcm/service")

def patch(name, pairs):
    f = J / name
    s = f.read_text()
    for old, new in pairs:
        if old not in s:
            sys.exit(f"::error::{name}: không tìm thấy: {old[:90]!r}")
        s = s.replace(old, new, 1)
    f.write_text(s)

# ============================================================
# A. InputEngine.kt — REWRITE phần chuột trái/phải
# ============================================================
patch("InputEngine.kt", [

    # ---------- 1. Thêm state cho fire + bộ lọc mượt ----------
    ('    private var lookDown = false\n',
     '    private var lookDown = false\n'
     '\n'
     '    // ===== FIRE BUTTON STATE (chuột trái/phải) =====\n'
     '    // Slot cố định trong TouchInjector cho ngón bắn — KHÔNG BAO GIỜ đổi\n'
     '    private var fireSlot = -1              // slot đang giữ, -1 = không giữ\n'
     '    private var fireKey: KeyConfig? = null // nút nào đang được giữ\n'
     '    private var fireX = 0f; private var fireY = 0f\n'
     '    private var smoothX = 0f; private var smoothY = 0f\n'
     '    private var lastMoveT = 0L\n'
     '    private val SMOOTH   = 0.55f\n'
     '    private val MIN_STEP = 0.4f\n'
     '    private val MAX_DT   = 33L\n'
     '    private var lastPointerCount = 0\n'
     '\n'
     '    // Nút chuột (-101/-102/-103) LUÔN là HOLD (mode 0)\n'
     '    private fun mode(k: KeyConfig): Int =\n'
     '        if (k.keyCode == -101 || k.keyCode == -102 || k.keyCode == -103) 0\n'
     '        else k.opt.optInt("mode", 0)\n'
     '\n'
     '    private fun isFire(k: KeyConfig) =\n'
     '        k.keyCode == -101 || k.keyCode == -102 || k.keyCode == -103\n'),

    # ---------- 2. mode(k) thay optInt ----------
    ('k.opt.optInt("mode", 0)', 'mode(k)'),

    # ---------- 3. DOWN: nếu là nút bắn → chiếm slot cố định, KHÔNG dùng pointer(k) ----------
    ('0 -> TouchInjector.down(id, cx(k), cy(k))',
     '0 -> {\n'
     '                if (isFire(k)) {\n'
     '                    // Nếu đã có ngón bắn đang giữ → ưu tiên nút mới, nhả nút cũ\n'
     '                    if (fireSlot >= 0) {\n'
     '                        TouchInjector.up(fireSlot)\n'
     '                        fireSlot = -1; fireKey = null\n'
     '                    }\n'
     '                    // Dùng slot riêng biệt cho nút bắn (dải 100-199 chỉ cho fire)\n'
     '                    val slot = 100 + (if (k.keyCode == -101) 0 else if (k.keyCode == -102) 1 else 2)\n'
     '                    fireSlot = slot; fireKey = k\n'
     '                    fireX = cx(k); fireY = cy(k)\n'
     '                    smoothX = fireX; smoothY = fireY\n'
     '                    lastMoveT = System.currentTimeMillis()\n'
     '                    TouchInjector.down(slot, fireX, fireY)\n'
     '                    return\n'
     '                }\n'
     '                TouchInjector.down(id, cx(k), cy(k))\n'
     '            }'),

    # ---------- 4. UP: chỉ nhả nếu đúng là ngón bắn đang giữ ----------
    ('TouchInjector.up(id)',
     'if (isFire(k)) {\n'
     '                // Chỉ nhả slot nếu key này là key đang giữ\n'
     '                if (fireKey === k || fireKey?.keyCode == k.keyCode) {\n'
     '                    TouchInjector.up(fireSlot)\n'
     '                    fireSlot = -1; fireKey = null\n'
     '                    smoothX = 0f; smoothY = 0f; lastMoveT = 0L\n'
     '                }\n'
     '                return\n'
     '            }\n'
     '            TouchInjector.up(id)'),

    # ---------- 5. Kéo tâm: dùng fireSlot thay fireId ----------
    ('        pendingX += dx * prefs.getInt("sx$s", def) / 100f\n'
     '        pendingY += dy * prefs.getInt("sy$s", def) / 100f\n',
     '        val mx = dx * prefs.getInt("sx$s", def) / 100f\n'
     '        val my = dy * prefs.getInt("sy$s", def) / 100f\n'
     '        // ===== FIRE MODE: ngón bắn bám con trỏ =====\n'
     '        if (fireSlot >= 0) {\n'
     '            val w = screen.widthPixels.toFloat()\n'
     '            val h = screen.heightPixels.toFloat()\n'
     '            // 1) Cộng dồn vào đích, kẹp trong vùng an toàn (viền 4%)\n'
     '            val tx = (fireX + mx).coerceIn(w * 0.04f, w * 0.96f)\n'
     '            val ty = (fireY + my).coerceIn(h * 0.04f, h * 0.96f)\n'
     '            // 2) EMA làm mượt\n'
     '            val kf = 1f - SMOOTH\n'
     '            smoothX += (tx - smoothX) * kf\n'
     '            smoothY += (ty - smoothY) * kf\n'
     '            // 3) Dead-zone\n'
     '            val ddx = smoothX - fireX\n'
     '            val ddy = smoothY - fireY\n'
     '            if (ddx * ddx + ddy * ddy >= MIN_STEP * MIN_STEP) {\n'
     '                // 4) Gom event theo MAX_DT\n'
     '                val now = System.currentTimeMillis()\n'
     '                if (now - lastMoveT >= MAX_DT) {\n'
     '                    fireX = smoothX; fireY = smoothY\n'
     '                    TouchInjector.move(fireSlot, fireX, fireY)\n'
     '                    lastMoveT = now\n'
     '                }\n'
     '            }\n'
     '            return\n'
     '        }\n'
     '        pendingX += mx\n'
     '        pendingY += my\n'),

    # ---------- 6. Bỏ toggle bằng nút chuột (gây loạn) ----------
    ('if (!looking) { onPointer(e); return }',
     'if (!looking) {\n'
     '            // Toggle ẩn/hiện chỉ bằng phím bàn phím, KHÔNG bằng nút chuột\n'
     '            onPointer(e); return\n'
     '        }'),

    # ---------- 7. ACTION_UP toàn cục: KHÔNG kill fireSlot (ngón khác up không ảnh hưởng) ----------
    ('override fun onTouchEvent(e: MotionEvent): Boolean {',
     'override fun onTouchEvent(e: MotionEvent): Boolean {\n'
     '        // KHÔNG kill fireSlot ở đây — fireSlot được quản lý riêng qua key events\n'
     '        lastPointerCount = e.pointerCount'),

    # ---------- 8. Joy không dính ----------
    ('if (joyDown) { TouchInjector.up(0); joyDown = false }',
     'TouchInjector.up(0); joyDown = false'),

    # ---------- 9. Bỏ phím Y mặc định ----------
    ('prefs.getInt("toggleKey", KeyEvent.KEYCODE_Y)',
     'prefs.getInt("toggleKey", -1)'),
])

# ============================================================
# B. FloatingService.kt — nhỏ gọn (giữ nguyên patch cũ nếu đã có)
# ============================================================
patch("FloatingService.kt", [
    ('"toggleKey", KeyEvent.KEYCODE_Y)', '"toggleKey")'),
])
EOF

echo "✅ Đã rewrite nút bắn — HOLD thuần, ngón độc lập, không bao giờ loạn"
