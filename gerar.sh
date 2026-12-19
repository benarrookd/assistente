#!/bin/bash
set -euo pipefail

ROOT="app"

rm -rf "$ROOT" build.gradle settings.gradle gradle.properties
mkdir -p "$ROOT/src/main/java/com/xadrez/assistente"
mkdir -p "$ROOT/src/main/res/drawable" "$ROOT/src/main/res/values"
mkdir -p "$ROOT/src/main/assets/pieces" "$ROOT/src/main/assets/stockfish"

# ============ 1) BAIXAR PEÇAS DO CHESS.COM (tema Neo) ============
echo "==> Baixando peças do chess.com (tema Neo)..."
PIECES=(wP wN wB wR wQ wK bP bN bB bR bQ bK)
URLS=(
    "https://www.chess.com/chess-themes/pieces/neo/150"
    "https://images.chesscomfiles.com/chess-themes/pieces/neo/150"
)
for p in "${PIECES[@]}"; do
    for u in "${URLS[@]}"; do
        if curl -sfL --max-time 20 "$u/$p.png" -o "$ROOT/src/main/assets/pieces/$p.png" 2>/dev/null \
           && [ -s "$ROOT/src/main/assets/pieces/$p.png" ]; then
            break
        fi
    done
done
echo "==> Peças: $(ls "$ROOT/src/main/assets/pieces" 2>/dev/null | wc -l)/12"

# ============ 1b) BAIXAR STOCKFISH (arm64-v8a) ============
echo "==> Baixando Stockfish (arm64-v8a)..."
SF_TAR="/tmp/stockfish.tar.gz"
for SF_URL in \
    "https://github.com/official-stockfish/Stockfish/releases/latest/download/stockfish-android-arm64-universal.tar.gz" \
    "https://github.com/official-stockfish/Stockfish/releases/latest/download/stockfish-android-arm64.tar.gz"
do
    if curl -sfL --max-time 90 "$SF_URL" -o "$SF_TAR"; then
        echo "    baixado de: $SF_URL"
        break
    fi
done

if [ -s "$SF_TAR" ]; then
    rm -rf /tmp/sf_extract && mkdir -p /tmp/sf_extract
    tar -xzf "$SF_TAR" -C /tmp/sf_extract 2>/dev/null || true
    SF_BIN=$(find /tmp/sf_extract -type f -name 'stockfish*' | head -n1)
    if [ -n "$SF_BIN" ]; then
        cp "$SF_BIN" "$ROOT/src/main/assets/stockfish/stockfish"
        chmod +x "$ROOT/src/main/assets/stockfish/stockfish"
        echo "==> Stockfish pronto ($(du -h "$SF_BIN" | cut -f1))"
    else
        echo "AVISO: binário não encontrado dentro do tar"
    fi
else
    echo "AVISO: download do Stockfish falhou — app roda sem sugestões"
fi

# ============ 2) ARQUIVOS GRADLE ============
cat > settings.gradle <<'EOF'
rootProject.name = "XadrezAssistente"
include ':app'
EOF

cat > build.gradle <<'EOF'
buildscript {
    ext.kotlin_version = '1.9.22'
    repositories { google(); mavenCentral() }
    dependencies {
        classpath 'com.android.tools.build:gradle:8.2.2'
        classpath "org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version"
    }
}
allprojects { repositories { google(); mavenCentral() } }
EOF

cat > gradle.properties <<'EOF'
android.useAndroidX=true
org.gradle.jvmargs=-Xmx2g
EOF

cat > "$ROOT/build.gradle" <<'EOF'
plugins {
    id 'com.android.application'
    id 'org.jetbrains.kotlin.android'
}
android {
    namespace 'com.xadrez.assistente'
    compileSdk 34
    defaultConfig {
        applicationId "com.xadrez.assistente"
        minSdk 26
        targetSdk 34
        versionCode 1
        versionName "1.0"
    }
    buildTypes { release { minifyEnabled false } }
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = '17' }
}
dependencies {
    implementation 'androidx.core:core-ktx:1.12.0'
    implementation 'androidx.appcompat:appcompat:1.6.1'
    implementation 'com.google.mlkit:text-recognition:16.0.0'
    implementation 'com.google.android.gms:play-services-tasks:18.1.0'
}
EOF

# ============ 3) MANIFEST + ÍCONE ============
cat > "$ROOT/src/main/AndroidManifest.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PROJECTION"/>
    <application
        android:allowBackup="true"
        android:icon="@drawable/ic_launcher"
        android:label="Xadrez Assistente"
        android:theme="@style/Theme.AppCompat.Light.NoActionBar">
        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
        <service android:name=".OverlayService" android:exported="false"
                 android:foregroundServiceType="mediaProjection"/>
    </application>
</manifest>
EOF

cat > "$ROOT/src/main/res/drawable/ic_launcher.xml" <<'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:aapt="http://schemas.android.com/aapt"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:pathData="M0,0h108v108h-108z">
        <aapt:attr name="android:fillColor">
            <gradient android:startX="0" android:startY="0"
                      android:endX="108" android:endY="108" android:type="linear">
                <item android:color="#1B5E20" android:offset="0"/>
                <item android:color="#4CAF50" android:offset="1"/>
            </gradient>
        </aapt:attr>
    </path>
    <path android:fillColor="#FFFFFF"
        android:pathData="M14,14h20v20h-20z M54,14h20v20h-20z M34,34h20v20h-20z M74,34h20v20h-20z M14,54h20v20h-20z M54,54h20v20h-20z M34,74h20v20h-20z M74,74h20v20h-20z"/>
    <path android:fillColor="#FFFFFF" android:pathData="M70,42a16,16 0 1,1 0,32a16,16 0 1,1 0,-32z"/>
    <path android:fillColor="#4CAF50" android:pathData="M70,48a10,10 0 1,1 0,20a10,10 0 1,1 0,-20z"/>
    <path android:fillColor="#FFFFFF" android:pathData="M79,70l14,14l-5,5l-14,-14z"/>
</vector>
EOF

# ============ 4) ScreenTextReader.kt ============
cat > "$ROOT/src/main/java/com/xadrez/assistente/ScreenTextReader.kt" <<'EOF'
package com.xadrez.assistente

import android.graphics.Bitmap
import android.graphics.Rect
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions

data class TextBlock(val text: String, val box: Rect)

object ScreenTextReader {
    fun readTextBlocks(bmp: Bitmap): List<TextBlock> {
        val rec = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        try {
            val result = Tasks.await(rec.process(InputImage.fromBitmap(bmp, 0)))
            return result.textBlocks.flatMap { it.lines }.map { line ->
                TextBlock(line.text.trim(), line.boundingBox ?: Rect())
            }.filter { it.text.isNotEmpty() }
        } finally {
            rec.close()
        }
    }
}
EOF

# ============ 5) BoardReader.kt ============
cat > "$ROOT/src/main/java/com/xadrez/assistente/BoardReader.kt" <<'EOF'
package com.xadrez.assistente

import android.graphics.Bitmap
import kotlin.math.max

object BoardReader {
    data class Board(val left: Int, val top: Int, val side: Int)

    fun locate(bmp: Bitmap): Board? {
        val blocks = ScreenTextReader.readTextBlocks(bmp)
        val letters = blocks.filter { it.text.length == 1 && it.text[0] in 'a'..'h' }
        val numbers = blocks.filter { it.text.length == 1 && it.text[0] in '1'..'8' }
        if (letters.size < 4 || numbers.size < 4) return null
        val xs = letters.map { it.box.centerX() }.sorted()
        val ys = numbers.map { it.box.centerY() }.sorted()
        val left = xs.first()
        val right = xs.last()
        val top = ys.first()
        val bottom = ys.last()
        val side = max(right - left, bottom - top)
        if (side < 100) return null
        return Board(left, top, side)
    }
}
EOF

# ============ 6) PieceClassifier.kt ============
cat > "$ROOT/src/main/java/com/xadrez/assistente/PieceClassifier.kt" <<'EOF'
package com.xadrez.assistente

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory

object PieceClassifier {
    private val templates = mutableMapOf<String, Bitmap>()
    private const val SIZE = 64

    fun init(ctx: Context) {
        if (templates.isNotEmpty()) return
        val names = listOf("wP","wN","wB","wR","wQ","wK","bP","bN","bB","bR","bQ","bK")
        for (n in names) {
            try {
                ctx.assets.open("pieces/$n.png").use { inp ->
                    val bmp: Bitmap? = BitmapFactory.decodeStream(inp)
                    if (bmp != null) {
                        templates[n] = bmp
                    }
                }
            } catch (_: Exception) {
                // peça ausente
            }
        }
    }

    fun classify(square: Bitmap): String? {
        if (templates.isEmpty()) return null
        val sq = Bitmap.createScaledBitmap(square, SIZE, SIZE, true)
        var best: String? = null
        var bestDiff = Double.MAX_VALUE
        for ((name, tpl) in templates) {
            val t = Bitmap.createScaledBitmap(tpl, SIZE, SIZE, true)
            val d = diff(sq, t)
            if (d < bestDiff) {
                bestDiff = d
                best = name
            }
        }
        return if (best != null && bestDiff < 3000) best else null
    }

    private fun diff(a: Bitmap, t: Bitmap): Double {
        var sum = 0.0
        var count = 0
        for (y in 0 until SIZE) {
            for (x in 0 until SIZE) {
                val tp = t.getPixel(x, y)
                if ((tp ushr 24) < 128) continue
                val ap = a.getPixel(x, y)
                val dr = ((ap shr 16) and 0xff) - ((tp shr 16) and 0xff)
                val dg = ((ap shr 8) and 0xff) - ((tp shr 8) and 0xff)
                val db = (ap and 0xff) - (tp and 0xff)
                sum += (dr * dr + dg * dg + db * db).toDouble()
                count++
            }
        }
        return if (count > 200) sum / count else Double.MAX_VALUE
    }
}
EOF

# ============ 7) FenBuilder.kt ============
cat > "$ROOT/src/main/java/com/xadrez/assistente/FenBuilder.kt" <<'EOF'
package com.xadrez.assistente

import android.graphics.Bitmap

object FenBuilder {
    fun detectWhiteBottom(bmp: Bitmap, board: BoardReader.Board): Boolean {
        val blocks = ScreenTextReader.readTextBlocks(bmp)
        val one = blocks.find { it.text == "1" }
        val eight = blocks.find { it.text == "8" }
        val midY = board.top + board.side / 2f
        if (one != null) return one.box.centerY() > midY
        if (eight != null) return eight.box.centerY() < midY
        return true
    }

    fun build(bmp: Bitmap, board: BoardReader.Board, whiteBottom: Boolean): String {
        val q = board.side / 8f
        val sb = StringBuilder()
        for (fenRank in 0..7) {
            var empty = 0
            for (fenFile in 0..7) {
                val screenRow = if (whiteBottom) fenRank else 7 - fenRank
                val screenCol = if (whiteBottom) fenFile else 7 - fenFile
                val x0 = (board.left + screenCol * q).toInt()
                val y0 = (board.top + screenRow * q).toInt()
                val w = q.toInt().coerceAtLeast(1)
                val sq = Bitmap.createBitmap(bmp, x0, y0, w, w)
                val p = PieceClassifier.classify(sq)
                if (p == null) {
                    empty++
                } else {
                    if (empty > 0) {
                        sb.append(empty)
                        empty = 0
                    }
                    val isWhite = p.startsWith("w")
                    val letter = p[1]
                    if (isWhite) sb.append(letter.uppercaseChar())
                    else sb.append(letter.lowercaseChar())
                }
            }
            if (empty > 0) sb.append(empty)
            if (fenRank < 7) sb.append('/')
        }
        val turn = if (whiteBottom) "w" else "b"
        return "$sb $turn KQkq - 0 1"
    }
}
EOF

# ============ 8) StockfishEngine.kt ============
cat > "$ROOT/src/main/java/com/xadrez/assistente/StockfishEngine.kt" <<'EOF'
package com.xadrez.assistente

import android.content.Context
import java.io.BufferedReader
import java.io.BufferedWriter
import java.io.File
import java.io.InputStreamReader
import java.io.OutputStreamWriter

class StockfishEngine(private val ctx: Context) {
    private var proc: Process? = null
    private var writer: BufferedWriter? = null
    private var reader: BufferedReader? = null

    fun start() {
        val bin = File(ctx.filesDir, "stockfish")
        if (!bin.exists()) {
            try {
                val inp = ctx.assets.open("stockfish/stockfish")
                try {
                    val out = bin.outputStream()
                    try {
                        inp.copyTo(out)
                    } finally {
                        out.close()
                    }
                } finally {
                    inp.close()
                }
                bin.setExecutable(true)
            } catch (e: Exception) {
                return
            }
        }
        try {
            proc = ProcessBuilder(bin.absolutePath).redirectErrorStream(true).start()
            writer = BufferedWriter(OutputStreamWriter(proc!!.outputStream))
            reader = BufferedReader(InputStreamReader(proc!!.inputStream))
            send("uci")
            readUntil("uciok")
            send("setoption name Threads value 1")
            send("setoption name Hash value 16")
            send("isready")
            readUntil("readyok")
        } catch (e: Exception) {
            proc = null
            writer = null
            reader = null
        }
    }

    fun bestMove(fen: String, depth: Int = 12): String? {
        if (proc == null) return null
        send("position fen $fen")
        send("go depth $depth")
        val line = readUntil("bestmove") ?: return null
        return line.split(" ").getOrNull(1)
    }

    private fun send(c: String) {
        try {
            writer?.write("$c\n")
            writer?.flush()
        } catch (_: Exception) {}
    }

    private fun readUntil(tok: String): String? {
        try {
            while (true) {
                val l = reader?.readLine() ?: return null
                if (l.contains(tok)) return l
            }
        } catch (e: Exception) {
            return null
        }
    }

    fun stop() {
        try { proc?.destroy() } catch (_: Exception) {}
    }
}
EOF

# ============ 9) MainActivity.kt ============
cat > "$ROOT/src/main/java/com/xadrez/assistente/MainActivity.kt" <<'EOF'
package com.xadrez.assistente

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.media.projection.MediaProjectionManager
import android.net.Uri
import android.os.Bundle
import android.os.Parcelable
import android.provider.Settings
import android.widget.Button
import android.widget.LinearLayout
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity

class MainActivity : AppCompatActivity() {

    private val projLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { res ->
        val data: Intent? = res.data
        if (res.resultCode == Activity.RESULT_OK && data != null) {
            val i = Intent(this, OverlayService::class.java)
            i.putExtra("code", res.resultCode)
            i.putExtra("data", data as Parcelable)
            startForegroundService(i)
            finish()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val layout = LinearLayout(this)
        layout.orientation = LinearLayout.VERTICAL
        layout.setPadding(40, 100, 40, 40)

        val btn = Button(this)
        btn.text = "Iniciar Assistente"
        btn.setOnClickListener {
            if (!Settings.canDrawOverlays(this@MainActivity)) {
                val i = Intent(
                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.parse("package:$packageName")
                )
                startActivity(i)
            } else {
                val mpm = getSystemService(Context.MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
                projLauncher.launch(mpm.createScreenCaptureIntent())
            }
        }
        layout.addView(btn)
        setContentView(layout)
    }
}
EOF

# ============ 10) OverlayService.kt ============
cat > "$ROOT/src/main/java/com/xadrez/assistente/OverlayService.kt" <<'EOF'
package com.xadrez.assistente

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Bitmap
import android.graphics.PixelFormat
import android.hardware.display.DisplayManager
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.Gravity
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView
import java.util.concurrent.Executors

class OverlayService : Service() {
    private var wm: WindowManager? = null
    private var overlayLayout: LinearLayout? = null
    private var overlayText: TextView? = null
    private var projection: MediaProjection? = null
    private var imageReader: ImageReader? = null
    private var engine: StockfishEngine? = null
    private val exec = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var lastCapture = 0L
    private var lastBitmap: Bitmap? = null
    private var manualWhiteBottom: Boolean? = null

    @Suppress("DEPRECATION")
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        createChannel()
        val notif = buildNotif()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(1, notif, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION)
        } else {
            startForeground(1, notif)
        }
        val code = intent?.getIntExtra("code", -1) ?: -1
        val data: Intent? = intent?.getParcelableExtra("data")
        if (code != -1 && data != null) {
            startProjection(code, data)
        }
        showOverlay()
        PieceClassifier.init(this)
        exec.execute {
            val e = StockfishEngine(this)
            e.start()
            engine = e
        }
        return START_STICKY
    }

    private fun startProjection(code: Int, data: Intent) {
        val mpm = getSystemService(Context.MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
        projection = mpm.getMediaProjection(code, data)
        val metrics = resources.displayMetrics
        val w = metrics.widthPixels
        val h = metrics.heightPixels
        val ir = ImageReader.newInstance(w, h, PixelFormat.RGBA_8888, 2)
        imageReader = ir
        projection?.createVirtualDisplay(
            "cap", w, h, metrics.densityDpi,
            DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
            ir.surface, null, main
        )
        ir.setOnImageAvailableListener({ r ->
            val now = System.currentTimeMillis()
            if (now - lastCapture < 1200) {
                r.acquireLatestImage()?.close()
                return@setOnImageAvailableListener
            }
            lastCapture = now
            val img = r.acquireLatestImage() ?: return@setOnImageAvailableListener
            val plane = img.planes[0]
            val bmp = Bitmap.createBitmap(
                plane.rowStride / plane.pixelStride,
                img.height,
                Bitmap.Config.ARGB_8888
            )
            bmp.copyPixelsFromBuffer(plane.buffer)
            img.close()
            lastBitmap = bmp
            analyze(bmp)
        }, main)
    }

    private fun analyze(bmp: Bitmap) {
        exec.execute {
            try {
                val board = BoardReader.locate(bmp) ?: return@execute
                val whiteBottom = manualWhiteBottom ?: FenBuilder.detectWhiteBottom(bmp, board)
                val fen = FenBuilder.build(bmp, board, whiteBottom)
                val move = engine?.bestMove(fen, 12) ?: "?"
                main.post { overlayText?.text = "♟️ $move" }
            } catch (_: Exception) {}
        }
    }

    private fun showOverlay() {
        wm = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        val layout = LinearLayout(this)
        layout.orientation = LinearLayout.HORIZONTAL
        layout.setBackgroundColor(0xCC000000.toInt())
        layout.setPadding(24, 16, 24, 16)

        val txt = TextView(this)
        txt.text = "♟️ ..."
        txt.setTextColor(0xFFFFFFFF.toInt())
        overlayText = txt

        val btn = TextView(this)
        btn.text = "  🔄"
        btn.setTextColor(0xFFFFFFFF.toInt())
        btn.setPadding(16, 0, 0, 0)
        btn.setOnClickListener {
            manualWhiteBottom = !(manualWhiteBottom ?: true)
            lastBitmap?.let { b -> analyze(b) }
        }

        layout.addView(txt)
        layout.addView(btn)

        val lp = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT
        )
        lp.gravity = Gravity.TOP or Gravity.START
        lp.x = 40
        lp.y = 200

        overlayLayout = layout
        wm?.addView(layout, lp)
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(
                NotificationChannel("ov", "Assistente", NotificationManager.IMPORTANCE_LOW)
            )
        }
    }

    @Suppress("DEPRECATION")
    private fun buildNotif(): Notification {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            return Notification.Builder(this, "ov")
                .setContentTitle("Xadrez Assistente")
                .setContentText("Ativo")
                .setSmallIcon(android.R.drawable.ic_menu_info_details)
                .build()
        } else {
            return Notification.Builder(this)
                .setContentTitle("Xadrez Assistente")
                .setContentText("Ativo")
                .setSmallIcon(android.R.drawable.ic_menu_info_details)
                .build()
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        try { imageReader?.close() } catch (_: Exception) {}
        try { projection?.stop() } catch (_: Exception) {}
        try { engine?.stop() } catch (_: Exception) {}
        overlayLayout?.let { wm?.removeView(it) }
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
EOF

# ============ 11) BUILD ============
[ ! -f gradlew ] && gradle wrapper --gradle-version 8.2
chmod +x gradlew
./gradlew assembleDebug --no-daemon
cp "$ROOT/build/outputs/apk/debug/app-debug.apk" ./XadrezAssistente.apk
echo "==> APK gerado: XadrezAssistente.apk"