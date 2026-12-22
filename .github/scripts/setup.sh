#!/bin/bash
set -euo pipefail

J=app/src/main/java/com/toolmousepcm
R=app/src/main/res
mkdir -p $J/{service,cursor,otg,permission,model,data} $R/{values,xml,raw,drawable-nodpi,drawable}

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
        minSdk = 24
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }
    buildTypes { release { isMinifyEnabled = false }; debug { isMinifyEnabled = false } }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
    packaging {
        resources.excludes += listOf(
            "META-INF/AL2.0","META-INF/LGPL2.1","META-INF/DEPENDENCIES",
            "META-INF/LICENSE","META-INF/NOTICE","META-INF/*.kotlin_module")
    }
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

        <activity
            android:name=".GameActivity"
            android:screenOrientation="sensorLandscape"
            android:configChanges="orientation|screenSize|screenLayout|smallestScreenSize"
            android:exported="false"/>
    </application>
</manifest>
EOF

# ============ RES ============
cat > $R/values/strings.xml << 'EOF'
<resources>
    <string name="app_name">Tool Mouse Pro</string>
</resources>
EOF

cat > $R/drawable/fox_menu_bg.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient android:angle="135"
        android:startColor="#CC001428"
        android:centerColor="#CC006B8F"
        android:endColor="#CC001428"/>
    <corners android:radius="24dp"/>
    <stroke android:width="2dp" android:color="#FF00E5FF"/>
</shape>
EOF

cat > $R/drawable/btn_neon.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient android:angle="0"
        android:startColor="#CC003D4A"
        android:endColor="#CC001F2E"/>
    <corners android:radius="14dp"/>
    <stroke android:width="1dp" android:color="#CC00E5FF"/>
</shape>
EOF

cat > $R/xml/file_paths.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<paths><files-path name="files" path="."/></paths>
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

# ============ MODEL: GAME ============
cat > $J/model/Game.kt << 'EOF'
package com.toolmousepcm.model

data class Game(
    val id: String,
    val name: String,
    val packageName: String
)
EOF

# ============ DATA: GAME STORE ============
cat > $J/data/GameStore.kt << 'EOF'
package com.toolmousepcm.data

import android.content.Context
import com.toolmousepcm.model.Game
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

object GameStore {
    private const val PREFS = "games_store"
    private const val KEY = "games"

    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun list(c: Context): List<Game> {
        val raw = prefs(c).getString(KEY, "[]") ?: "[]"
        val arr = JSONArray(raw)
        val out = mutableListOf<Game>()
        for (i in 0 until arr.length()) {
            val o = arr.getJSONObject(i)
            out += Game(o.getString("id"), o.getString("name"), o.getString("pkg"))
        }
        return out
    }

    fun save(c: Context, list: List<Game>) {
        val arr = JSONArray()
        list.forEach {
            arr.put(JSONObject().put("id", it.id).put("name", it.name).put("pkg", it.packageName))
        }
        prefs(c).edit().putString(KEY, arr.toString()).apply()
    }

    fun add(c: Context, name: String, pkg: String): Game {
        val g = Game(UUID.randomUUID().toString(), name, pkg)
        val all = list(c).toMutableList()
        all += g
        save(c, all)
        return g
    }

    fun remove(c: Context, id: String) {
        save(c, list(c).filterNot { it.id == id })
    }

    // Mapping riêng theo từng game id
    fun mapping(c: Context, gameId: String): String =
        c.getSharedPreferences("map_$gameId", Context.MODE_PRIVATE).getString("keys", "[]") ?: "[]"

    fun saveMapping(c: Context, gameId: String, json: String) {
        c.getSharedPreferences("map_$gameId", Context.MODE_PRIVATE)
            .edit().putString("keys", json).apply()
    }
}
EOF

# ============ CURSOR OVERLAY ============
cat > $J/cursor/CursorOverlay.kt << 'EOF'
package com.toolmousepcm.cursor

import android.content.Context
import android.graphics.*
import android.graphics.drawable.GradientDrawable
import android.view.*

class CursorOverlay(private val ctx: Context) {
    private val wm = ctx.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private var view: View? = null
    private var size = 48
    private var style = 0

    fun show() {
        if (view != null) return
        val v = object : View(ctx) {
            override fun onDraw(canvas: Canvas) {
                val p = Paint(Paint.ANTI_ALIAS_FLAG)
                p.color = 0xFF00E5FF.toInt()
                p.style = Paint.Style.STROKE
                p.strokeWidth = 4f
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
        val lp = WindowManager.LayoutParams(
            size, size, WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,
            PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.TOP or Gravity.START; x = 300; y = 300 }
        wm.addView(v, lp)
        view = v
    }

    fun hide() {
        view?.let { wm.removeView(it) }
        view = null
    }

    fun resize(newSize: Int) {
        size = newSize.coerceIn(24, 160)
        view?.let {
            val lp = it.layoutParams as WindowManager.LayoutParams
            lp.width = size; lp.height = size
            wm.updateViewLayout(it, lp)
        }
    }

    fun setStyle(s: Int) { style = s; view?.invalidate() }
}
EOF

# ============ FLOATING SERVICE ============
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
import com.toolmousepcm.data.GameStore
import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.abs

class FloatingService : Service() {
    private lateinit var wm: WindowManager
    private var panel: FrameLayout? = null
    private var bubble: View? = null
    private var selected: TextView? = null
    private var gameId: String? = null
    private lateinit var root: FrameLayout

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
        startForeground(1, NotificationCompat.Builder(this, "tpc")
            .setContentTitle("Tool Mouse Pro")
            .setContentText("Trình đặt phím đang chạy • Hezpor")
            .setSmallIcon(android.R.drawable.ic_menu_edit).build())
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val newGame = intent?.getStringExtra("gameId")
        if (newGame != null) gameId = newGame
        if (panel == null) openEditor()
        return START_STICKY
    }

    private fun round(color: Int) = GradientDrawable().apply {
        setColor(color); setCornerRadius(200f)
        setStroke(4, 0xFF00E5FF.toInt())
    }

    private fun chip(t: String, color: Int) = TextView(this).apply {
        text = t; textSize = 14f; gravity = Gravity.CENTER
        setTextColor(Color.WHITE); background = round(color)
        setPadding(24, 16, 24, 16)
    }

    private fun params(w: Int, h: Int, flags: Int) = WindowManager.LayoutParams(
        w, h, WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY, flags, PixelFormat.TRANSLUCENT
    ).apply { gravity = Gravity.TOP or Gravity.START }

    private fun drag(v: View, pos: () -> Pair<Float, Float>,
                     move: (Float, Float) -> Unit, tap: () -> Unit) {
        var dx = 0f; var dy = 0f; var sx = 0f; var sy = 0f; var moved = false
        v.setOnTouchListener { _, e ->
            when (e.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    val p = pos()
                    sx = e.rawX; sy = e.rawY; dx = p.first - sx; dy = p.second - sy; moved = false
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

    private fun addKey(type: String, name: String, x: Float, y: Float, size: Int = 0) {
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
        bubble?.let { runCatching { wm.removeView(it) } }
        bubble = null

        root = object : FrameLayout(this) {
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
        tool("+ Phím") { addKey("key", "?", 500f, 300f) }
        tool("+ WASD") { addKey("joy", "W\nA S D", 200f, 500f) }
        tool("+ Chuột L") { addKey("mouse", "LMB", 900f, 400f) }
        tool("+ Chuột R") { addKey("mouse", "RMB", 1000f, 250f) }
        tool("+ Tâm ngắm") { addKey("aim", "◎", 800f, 300f) }
        tool("+ Nhảy") { addKey("key", "SPACE", 1100f, 550f) }
        tool("+ Cuộn") { addKey("scroll", "⇅", 1200f, 400f) }
        tool("+ Free Look") { addKey("free", "FREE", 350f, 250f) }
        tool("+ Macro") { addKey("macro", "M1", 350f, 400f) }

        fun resize(step: Int) {
            val v = selected ?: return
            val p = v.layoutParams
            p.width = (p.width + step).coerceIn(80, 420)
            p.height = p.width
            v.layoutParams = p
        }
        tool("To +") { resize(20) }
        tool("Nhỏ −") { resize(-20) }
        tool("Xóa") { selected?.let { root.removeView(it) }; selected = null }
        tool("💾 Lưu & Đóng") { closeEditor() }

        val scroll = HorizontalScrollView(this).apply {
            setPadding(24, 24, 24, 24)
            addView(bar)
        }
        root.addView(scroll, FrameLayout.LayoutParams(-2, -2,
            Gravity.TOP or Gravity.CENTER_HORIZONTAL))

        val saved = CommonData.mapping(this, gameId)
        runCatching {
            val a = JSONArray(saved)
            for (i in 0 until a.length()) {
                val o = a.getJSONObject(i)
                addKey(o.getString("t"), o.getString("n"),
                    o.getDouble("x").toFloat(), o.getDouble("y").toFloat(), o.optInt("s"))
            }
        }

        wm.addView(root, params(-1, -1, WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN))
        root.isFocusableInTouchMode = true
        root.requestFocus()
        panel = root
    }

    private fun closeEditor() {
        val p = panel ?: return
        val a = JSONArray()
        for (i in 0 until p.childCount) {
            val v = p.getChildAt(i) as? TextView ?: continue
            a.put(JSONObject().put("t", v.tag).put("n", v.text.toString())
                .put("s", v.layoutParams.width)
                .put("x", v.x.toDouble()).put("y", v.y.toDouble()))
        }
        CommonData.saveMapping(this, gameId, a.toString())
        runCatching { wm.removeView(p) }
        panel = null; selected = null
        stopSelf()
    }

    override fun onDestroy() {
        panel?.let { runCatching { wm.removeView(it) } }
        bubble?.let { runCatching { wm.removeView(it) } }
        super.onDestroy()
    }
}

// Helper để dùng gameId khi service không truyền
object CommonData {
    fun mapping(c: android.content.Context, gameId: String?): String {
        val id = gameId ?: "default"
        return c.getSharedPreferences("map_$id", android.content.Context.MODE_PRIVATE)
            .getString("keys", "[]") ?: "[]"
    }
    fun saveMapping(c: android.content.Context, gameId: String?, json: String) {
        val id = gameId ?: "default"
        c.getSharedPreferences("map_$id", android.content.Context.MODE_PRIVATE)
            .edit().putString("keys", json).apply()
    }
}
EOF

# ============ GAME ACTIVITY (MENU CÁO 9 ĐUÔI) ============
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
import com.toolmousepcm.service.CommonData

class GameActivity : AppCompatActivity() {

    private lateinit var game: Game
    private lateinit var overlay: CursorOverlay
    private var sensitivity = 1.0f

    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()

    private fun neonBtn(t: String, action: () -> Unit) = Button(this).apply {
        text = t
        setTextColor(Color.WHITE)
        textSize = 16f
        background = ContextCompat.getDrawable(this@GameActivity, R.drawable.btn_neon)
        setOnClickListener { action() }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        game = Game(
            intent.getStringExtra("id") ?: "",
            intent.getStringExtra("name") ?: "Game",
            intent.getStringExtra("pkg") ?: ""
        )

        // Nền gradient neon xanh trong suốt
        val bg = object : View(this) {
            override fun onDraw(canvas: android.graphics.Canvas) {
                val p = android.graphics.Paint().apply {
                    shader = android.graphics.LinearGradient(
                        0f, 0f, width.toFloat(), height.toFloat(),
                        intArrayOf(0xFF001428.toInt(), 0xFF006B8F.toInt(), 0xFF001428.toInt()),
                        null, android.graphics.Shader.TileMode.CLAMP)
                }
                canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), p)
            }
        }

        val root = FrameLayout(this)
        root.addView(bg, FrameLayout.LayoutParams(-1, -1))

        // Cáo 9 đuôi (dùng avatar)
        val foxId = resources.getIdentifier("avatar", "drawable", packageName)
        val fox = ImageView(this).apply {
            if (foxId != 0) setImageResource(foxId)
            scaleType = ImageView.ScaleType.CENTER_CROP
            setBackgroundColor(0x00000000)
        }
        root.addView(fox, FrameLayout.LayoutParams(dp(220), dp(220)).apply {
            gravity = Gravity.CENTER_HORIZONTAL or Gravity.TOP
            topMargin = dp(20)
        })

        // Tiêu đề
        val title = TextView(this).apply {
            text = "🦊 ${game.name}\nTOOL MOUSE PRO"
            textSize = 22f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setShadowLayer(20f, 0f, 0f, 0xFF00E5FF.toInt())
        }
        root.addView(title, FrameLayout.LayoutParams(-1, -2).apply {
            gravity = Gravity.CENTER_HORIZONTAL or Gravity.TOP
            topMargin = dp(250)
        })

        // Bảng menu chức năng
        val panel = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = ContextCompat.getDrawable(this@GameActivity, R.drawable.fox_menu_bg)
            setPadding(dp(20), dp(20), dp(20), dp(20))
        }

        val btnResume = neonBtn("▶ CHƠI / TIẾP TỤC") {
            // Bật overlay mapping
            val i = Intent(this, FloatingService::class.java).putExtra("gameId", game.id)
            ContextCompat.startForegroundService(this, i)
            // Chuyển sang game nếu có package
            if (game.packageName.isNotBlank()) {
                val launch = packageManager.getLaunchIntentForPackage(game.packageName)
                if (launch != null) startActivity(launch)
            }
            finish()
        }
        panel.addView(btnResume)

        panel.addView(neonBtn("⌨ Gán phím") {
            val i = Intent(this, FloatingService::class.java).putExtra("gameId", game.id)
            ContextCompat.startForegroundService(this, i)
        })

        panel.addView(neonBtn("🖱 Cài chuột (độ nhạy / con trỏ)") {
            val lp = panel.getChildAt(panel.childCount - 1).layoutParams
            val seek = SeekBar(this).apply {
                max = 30
                progress = (sensitivity * 10).toInt()
                setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
                    override fun onProgressChanged(s: SeekBar, p: Int, u: Boolean) {
                        sensitivity = (p / 10f).coerceAtLeast(0.2f)
                    }
                    override fun onStartTrackingTouch(s: SeekBar) {}
                    override fun onStopTrackingTouch(s: SeekBar) {}
                })
            }
            panel.addView(seek, lp)
        })

        panel.addView(neonBtn("⟲ Xoay kiểu con trỏ") {
            // Xoay qua 3 kiểu (vòng tròn, vuông, tâm ngắm)
            cursorStyle = (cursorStyle + 1) % 3
            overlay.setStyle(cursorStyle)
        })

        panel.addView(neonBtn("🎯 Macro (chạm • vuốt • chờ)") {
            Toast.makeText(this, "Macro: thêm bước bằng nút 'Macro' trong trình đặt phím", Toast.LENGTH_LONG).show()
        })

        panel.addView(neonBtn("← Quay lại danh sách game") { finish() })

        val scroll = ScrollView(this).apply { addView(panel) }
        root.addView(scroll, FrameLayout.LayoutParams(dp(340), -2).apply {
            gravity = Gravity.CENTER
        })

        setContentView(root)

        overlay = CursorOverlay(this)
        overlay.show()
    }

    private var cursorStyle = 0

    override fun onDestroy() {
        overlay.hide()
        super.onDestroy()
    }
}
EOF

# ============ MAIN ACTIVITY ============
cat > $J/MainActivity.kt << 'EOF'
package com.toolmousepcm

import android.content.Intent
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.widget.*
import androidx.appcompat.app.AppCompatActivity
import androidx.appcompat.widget.SwitchCompat
import com.toolmousepcm.data.GameStore
import com.toolmousepcm.model.Game
import com.toolmousepcm.permission.ShizukuHelper
import rikka.shizuku.Shizuku

class MainActivity : AppCompatActivity() {

    private lateinit var swShizuku: SwitchCompat
    private lateinit var swNotify: SwitchCompat
    private lateinit var swOverlay: SwitchCompat
    private lateinit var gameList: LinearLayout
    private lateinit var nameInput: EditText
    private lateinit var pkgInput: EditText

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
                android.net.Uri.parse("package:$packageName")))
            refreshStatus()
        }

        // Trang 2: Game của tôi
        val gamePage = column()
        nameInput = EditText(this).apply {
            hint = "Tên game (VD: Liên Quân)"
            setTextColor(Color.WHITE); setHintTextColor(0x88FFFFFF.toInt())
            background = box(0x88000000.toInt())
            setPadding(dp(14), dp(12), dp(14), dp(12))
        }
        pkgInput = EditText(this).apply {
            hint = "Package (VD: com.tencent.ig) — có thể để trống"
            setTextColor(Color.WHITE); setHintTextColor(0x88FFFFFF.toInt())
            background = box(0x88000000.toInt())
            setPadding(dp(14), dp(12), dp(14), dp(12))
        }
        gamePage.addView(nameInput, gap())
        gamePage.addView(pkgInput, gap())
        gamePage.addView(Button(this).apply {
            text = "➕ THÊM GAME"
            setTextColor(Color.WHITE)
            background = box(0xEE007C91.toInt())
            setOnClickListener {
                val n = nameInput.text.toString().trim()
                val p = pkgInput.text.toString().trim()
                if (n.isEmpty()) { toast("Nhập tên game"); return@setOnClickListener }
                GameStore.add(this@MainActivity, n, p)
                nameInput.text.clear(); pkgInput.text.clear()
                refreshGames()
            }
        }, gap())
        gameList = column()
        gamePage.addView(gameList)

        // Trang 3: Thông tin
        val infoPage = column()
        infoPage.addView(label("🦊 TOOL MOUSE PRO\nNgười tạo: Hezpor\n\n" +
            "Mapping phím chuột → chạm/vuốt Android\n" +
            "Kết nối Bluetooth / USB / OTG / Shizuku", 16f))

        val pages = listOf(permPage, gamePage, infoPage)
        val names = listOf("🔑 Quyền", "🎮 Game", "ℹ Thông tin")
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
        panel.addView(ScrollView(this).apply { addView(menu) },
            LinearLayout.LayoutParams(dp(170), -1))
        panel.addView(ScrollView(this).apply { addView(content) },
            LinearLayout.LayoutParams(0, -1, 1f))

        val root = FrameLayout(this)
        val bgId = resources.getIdentifier("bg", "raw", packageName)
        if (bgId != 0) {
            val vv = VideoView(this)
            vv.setVideoURI(android.net.Uri.parse("android.resource://$packageName/$bgId"))
            vv.setOnPreparedListener { mp ->
                mp.isLooping = true
                vv.start()
            }
            root.addView(vv, FrameLayout.LayoutParams(-1, -1, Gravity.CENTER))
        }
        root.addView(panel)
        setContentView(root)

        runCatching { Shizuku.addRequestPermissionResultListener(listener) }
        refreshGames()
    }

    private fun refreshGames() {
        gameList.removeAllViews()
        val list = GameStore.list(this)
        if (list.isEmpty()) {
            gameList.addView(label("Chưa có game nào. Thêm ở trên 👆", 14f).apply {
                setPadding(0, dp(12), 0, 0)
                setTextColor(0x88FFFFFF.toInt())
            })
            return
        }
        list.forEach { g ->
            val row = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                background = box(0x88000000.toInt())
                setPadding(dp(12), dp(10), dp(12), dp(10))
            }
            row.addView(label(g.name, 16f), LinearLayout.LayoutParams(0, -2, 1f))
            row.addView(Button(this).apply {
                text = "▶ CHƠI"
                textSize = 13f
                setTextColor(Color.WHITE)
                background = box(0xEE007C91.toInt())
                setOnClickListener { launchGame(g) }
            }, LinearLayout.LayoutParams(-2, -2).apply { marginEnd = dp(6) })
            row.addView(Button(this).apply {
                text = "🗑"
                textSize = 13f
                setTextColor(Color.WHITE)
                background = box(0xEEAA2233.toInt())
                setOnClickListener { GameStore.remove(this@MainActivity, g.id); refreshGames() }
            }, LinearLayout.LayoutParams(-2, -2))
            gameList.addView(row, gap())
        }
    }

    private fun launchGame(g: Game) {
        startActivity(Intent(this, GameActivity::class.java).apply {
            putExtra("id", g.id)
            putExtra("name", g.name)
            putExtra("pkg", g.packageName)
        })
    }

    override fun onResume() { super.onResume(); refreshStatus() }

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

# ============ TÀI NGUYÊN (ảnh + video) ============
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

echo "✅ Xong! Tất cả file đã được tạo."
