#!/bin/bash
set -euo pipefail

ROOT="app"

rm -rf "$ROOT" build.gradle settings.gradle gradle.properties
mkdir -p "$ROOT/src/main/java/com/xadrez/assistente"
mkdir -p "$ROOT/src/main/res/drawable" "$ROOT/src/main/res/values"
mkdir -p "$ROOT/src/main/assets/pieces"
mkdir -p "$ROOT/src/main/jniLibs/arm64-v8a"

# ============ 0) CHAVE DE ASSINATURA FIXA ============
# Com a mesma chave em todo build, o Android aceita atualizar por cima
# (acaba o erro "assinatura inconsistente"). Só precisa desinstalar o app
# antigo UMA vez.
base64 -d > "$ROOT/xadrez.keystore" <<'KSEOF'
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
dg6TZr80mfx0M6gjNix4AgInEA==
KSEOF

# ============ 1) BAIXAR PEÇAS DO CHESS.COM (tema Neo) ============
echo "==> Baixando peças do chess.com (tema Neo)..."
PIECES=(wp wn wb wr wq wk bp bn bb br bq bk)
URLS=(
    "https://images.chesscomfiles.com/chess-themes/pieces/neo/150"
    "https://www.chess.com/chess-themes/pieces/neo/150"
)
for p in "${PIECES[@]}"; do
    # o chess.com usa nomes minúsculos (wp.png); tenta também com a letra maiúscula
    UP="${p:0:1}$(echo "${p:1:1}" | tr '[:lower:]' '[:upper:]')"
    for name in "$p" "$UP"; do
        for u in "${URLS[@]}"; do
            if curl -sfL --max-time 20 "$u/$name.png" -o "$ROOT/src/main/assets/pieces/$p.png" 2>/dev/null \
               && [ -s "$ROOT/src/main/assets/pieces/$p.png" ]; then
                break 2
            fi
            rm -f "$ROOT/src/main/assets/pieces/$p.png"
        done
    done
done
NP=$(ls "$ROOT/src/main/assets/pieces" 2>/dev/null | wc -l)
echo "==> Peças: $NP/12"
if [ "$NP" -lt 12 ]; then
    echo "AVISO: faltaram peças! O app vai avisar 'peças não baixadas'."
fi

# ============ 1b) BAIXAR STOCKFISH (arm64-v8a) ============
# O binário vai para jniLibs como libstockfish.so: é a única forma de
# executá-lo no Android 10+ (a pasta de dados do app não permite executar).
echo "==> Baixando Stockfish (arm64-v8a)..."
SF_TAR="/tmp/stockfish.tar.gz"
rm -f "$SF_TAR"
SF_OK=0
for SF_URL in \
    "https://github.com/official-stockfish/Stockfish/releases/latest/download/stockfish-android-arm64-universal.tar.gz"
do
    if curl -sfL --max-time 300 "$SF_URL" -o "$SF_TAR" && [ -s "$SF_TAR" ]; then
        echo "    baixado de: $SF_URL"
        rm -rf /tmp/sf_extract && mkdir -p /tmp/sf_extract
        tar -xzf "$SF_TAR" -C /tmp/sf_extract
        SF_BIN=$(find /tmp/sf_extract -type f -name 'stockfish-android-*' | head -n1)
        if [ -z "$SF_BIN" ]; then
            # plano B: o maior arquivo do pacote é o binário
            SF_BIN=$(find /tmp/sf_extract -type f -size +1000k -printf '%s %p\n' | sort -rn | head -n1 | cut -d' ' -f2-)
        fi
        if [ -n "$SF_BIN" ]; then
            cp "$SF_BIN" "$ROOT/src/main/jniLibs/arm64-v8a/libstockfish.so"
            chmod +x "$ROOT/src/main/jniLibs/arm64-v8a/libstockfish.so"
            echo "==> Stockfish pronto ($(du -h "$SF_BIN" | cut -f1))"
            SF_OK=1
        fi
        break
    fi
done
rm -rf /tmp/sf_extract "$SF_TAR"
if [ "$SF_OK" -ne 1 ]; then
    echo "ERRO: não consegui o Stockfish. O app vai abrir, mas sem sugestões de jogada."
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
org.gradle.jvmargs=-Xmx3g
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
        versionCode 2
        versionName "2.0"
        ndk { abiFilters 'arm64-v8a' }
    }
    signingConfigs {
        debug {
            storeFile file("xadrez.keystore")
            storePassword "android"
            keyAlias "xadrez"
            keyPassword "android"
        }
    }
    buildTypes {
        debug { signingConfig signingConfigs.debug }
        release { minifyEnabled false }
    }
    // extrai libstockfish.so para o disco, para poder executá-lo
    packaging { jniLibs { useLegacyPackaging = true } }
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
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <application
        android:allowBackup="true"
        android:largeHeap="true"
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
import com.google.mlkit.vision.text.TextRecognizer
import com.google.mlkit.vision.text.latin.TextRecognizerOptions

data class TextBlock(val text: String, val box: Rect)

object ScreenTextReader {
    private var rec: TextRecognizer? = null

    @Synchronized
    private fun recognizer(): TextRecognizer {
        val cur = rec
        if (cur != null) return cur
        val novo = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        rec = novo
        return novo
    }

    // Deve ser chamado fora da thread principal.
    fun read(bmp: Bitmap): List<TextBlock> {
        val result = Tasks.await(recognizer().process(InputImage.fromBitmap(bmp, 0)))
        val out = ArrayList<TextBlock>()
        for (block in result.textBlocks) {
            for (line in block.lines) {
                for (el in line.elements) {
                    val b = el.boundingBox ?: continue
                    val t = el.text.trim()
                    if (t.isNotEmpty()) out.add(TextBlock(t, b))
                }
            }
        }
        return out
    }

    @Synchronized
    fun close() {
        try { rec?.close() } catch (_: Exception) {}
        rec = null
    }
}
EOF

# ============ 5) BoardReader.kt ============
cat > "$ROOT/src/main/java/com/xadrez/assistente/BoardReader.kt" <<'EOF'
package com.xadrez.assistente

import android.graphics.Bitmap
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * Localiza o tabuleiro pelas coordenadas (a-h e 1-8) que o chess.com desenha
 * DENTRO do tabuleiro: letras no canto inferior direito da última linha e
 * números no canto superior esquerdo da primeira coluna.
 * (No chess.com: Configurações > Tabuleiro > Coordenadas > "Dentro".)
 */
object BoardReader {
    data class Board(val left: Int, val top: Int, val side: Int, val whiteBottom: Boolean)

    private const val LETTER_X = 0.86f  // centro da letra, em frações da casa
    private const val LETTER_Y = 0.86f
    private const val DIGIT_Y = 0.14f

    fun locate(blocks: List<TextBlock>, width: Int, height: Int): Board? {
        val letters = blocks.filter { it.text.length == 1 && it.text[0] in 'a'..'h' }
        val digits = blocks.filter { it.text.length == 1 && it.text[0] in '1'..'8' }

        // linha de letras com mais letras distintas
        var row: List<TextBlock> = emptyList()
        for (anchor in letters) {
            val tol = max(10, anchor.box.height())
            val group = letters
                .filter { abs(it.box.centerY() - anchor.box.centerY()) <= tol }
                .distinctBy { it.text[0] }
            if (group.size > row.size) row = group
        }
        if (row.size < 3) return null

        val sorted = row.sortedBy { it.text[0] }
        val first = sorted.first()
        val last = sorted.last()
        val dc = last.text[0] - first.text[0]
        if (dc == 0) return null
        val slope = (last.box.centerX() - first.box.centerX()).toFloat() / dc
        val q = abs(slope)                    // tamanho de uma casa em pixels
        if (q < 30f) return null
        val whiteBottom = slope > 0           // a..h da esquerda p/ direita = brancas embaixo

        var leftSum = 0f
        var rowY = 0f
        for (l in row) {
            val f = l.text[0] - 'a'
            val col = if (whiteBottom) f else 7 - f
            leftSum += l.box.centerX() - (col + LETTER_X) * q
            rowY += l.box.centerY()
        }
        val left = leftSum / row.size
        rowY /= row.size

        // topo: pelos números da coluna da esquerda; se não achar, pelas letras
        var colDigits: List<TextBlock> = emptyList()
        for (anchor in digits) {
            val tol = max(12f, q * 0.3f)
            val group = digits
                .filter { abs(it.box.centerX() - anchor.box.centerX()) <= tol }
                .filter { abs(it.box.centerX() - left) < q }
                .distinctBy { it.text[0] }
            if (group.size > colDigits.size) colDigits = group
        }
        val top: Float = if (colDigits.size >= 3) {
            var s = 0f
            for (d in colDigits) {
                val n = d.text[0] - '0'
                val r = if (whiteBottom) 8 - n else n - 1
                s += d.box.centerY() - (r + DIGIT_Y) * q
            }
            s / colDigits.size
        } else {
            rowY - (7 + LETTER_Y) * q
        }

        val side = q * 8
        if (left < -q || top < -q || left + side > width + q || top + side > height + q) return null
        return Board(left.roundToInt(), top.roundToInt(), side.roundToInt(), whiteBottom)
    }

    // ---------- Plano B: achar o tabuleiro pelas cores das casas ----------
    private val PALETTES = arrayOf(
        intArrayOf(238, 238, 210, 118, 150, 86),   // verde (padrão)
        intArrayOf(240, 217, 181, 181, 136, 99),   // marrom
        intArrayOf(234, 233, 210, 75, 115, 153),   // azul
        intArrayOf(222, 227, 230, 140, 162, 173)   // gelo
    )

    private fun near(c: Int, r: Int, g: Int, b: Int): Boolean {
        val dr = ((c shr 16) and 0xff) - r
        val dg = ((c shr 8) and 0xff) - g
        val db = (c and 0xff) - b
        return dr * dr + dg * dg + db * db < 1200
    }

    // maior sequência de posições com valor >= thr: [início, tamanho]
    private fun longestRun(v: IntArray, thr: Int): IntArray {
        var bestS = 0
        var bestL = 0
        var s = -1
        for (i in 0..v.size) {
            val on = i < v.size && v[i] >= thr
            if (on && s < 0) s = i
            if (!on && s >= 0) {
                if (i - s > bestL) { bestL = i - s; bestS = s }
                s = -1
            }
        }
        return intArrayOf(bestS, bestL)
    }

    /** whiteBottom vem como true; quem chama corrige com FenBuilder.detectWhiteBottom. */
    fun locateByColor(bmp: Bitmap): Board? {
        val step = 4
        val gw = bmp.width / step
        val gh = bmp.height / step
        if (gw < 20 || gh < 20) return null
        val all = IntArray(bmp.width * bmp.height)
        bmp.getPixels(all, 0, bmp.width, 0, 0, bmp.width, bmp.height)
        var best: Board? = null
        var bestHits = 0
        for (pal in PALETTES) {
            val rows = IntArray(gh)
            val cols = IntArray(gw)
            var hits = 0
            for (gy in 0 until gh) {
                for (gx in 0 until gw) {
                    val c = all[(gy * step) * bmp.width + gx * step]
                    if (near(c, pal[0], pal[1], pal[2]) || near(c, pal[3], pal[4], pal[5])) {
                        rows[gy]++
                        cols[gx]++
                        hits++
                    }
                }
            }
            if (hits <= bestHits) continue
            val ry = longestRun(rows, max(4, rows.max() / 4))
            val cx = longestRun(cols, max(4, cols.max() / 4))
            val sy = ry[1] * step
            val sx = cx[1] * step
            val side = min(sx, sy)
            if (side < 200 || side > min(bmp.width, bmp.height)) continue
            if (abs(sx - sy) > side * 0.15f) continue      // tem que ser quase quadrado
            bestHits = hits
            best = Board(cx[0] * step, ry[0] * step, side, true)
        }
        return best
    }
}
EOF

# ============ 6) PieceClassifier.kt ============
cat > "$ROOT/src/main/java/com/xadrez/assistente/PieceClassifier.kt" <<'EOF'
package com.xadrez.assistente

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.sqrt

object PieceClassifier {
    private const val N = 32
    private val NAMES = listOf("wp", "wn", "wb", "wr", "wq", "wk", "bp", "bn", "bb", "br", "bq", "bk")

    private class Tpl(val name: String, val px: IntArray)
    private val templates = ArrayList<Tpl>()

    @Synchronized
    fun init(ctx: Context) {
        if (templates.size == NAMES.size) return
        templates.clear()
        for (n in NAMES) {
            try {
                ctx.assets.open("pieces/$n.png").use { inp ->
                    val bmp = BitmapFactory.decodeStream(inp)
                    if (bmp != null) {
                        val s = Bitmap.createScaledBitmap(bmp, N, N, true)
                        val px = IntArray(N * N)
                        s.getPixels(px, 0, N, 0, 0, N, N)
                        templates.add(Tpl(n, px))
                    }
                }
            } catch (_: Exception) {
                // peça ausente
            }
        }
    }

    fun ready(): Boolean = templates.size == NAMES.size

    private fun red(c: Int) = (c shr 16) and 0xff
    private fun green(c: Int) = (c shr 8) and 0xff
    private fun blue(c: Int) = c and 0xff
    private fun lum(c: Int): Double = (red(c) * 299 + green(c) * 587 + blue(c) * 114) / 1000.0

    private fun avg3(p: Int, q: Int, r: Int): Int {
        val rr = (red(p) + red(q) + red(r)) / 3
        val gg = (green(p) + green(q) + green(r)) / 3
        val bb = (blue(p) + blue(q) + blue(r)) / 3
        return (0xFF shl 24) or (rr shl 16) or (gg shl 8) or bb
    }

    /** Retorna "wp", "bn", ... ou null se a casa estiver vazia. */
    fun classify(square: Bitmap): String? {
        if (templates.isEmpty()) return null
        val s = if (square.width == N && square.height == N) square
                else Bitmap.createScaledBitmap(square, N, N, true)
        val a = IntArray(N * N)
        s.getPixels(a, 0, N, 0, 0, N, N)

        // cor de fundo da casa (bordas esquerda, direita e topo, onde não há peça)
        val bg = avg3(a[16 * N + 1], a[16 * N + 30], a[1 * N + 16])
        val bgL = lum(bg)

        // casa vazia = região central lisa e parecida com o fundo
        var sum = 0.0
        var sum2 = 0.0
        var diff = 0.0
        var cnt = 0
        for (y in 8 until 24) {
            for (x in 8 until 24) {
                val l = lum(a[y * N + x])
                sum += l
                sum2 += l * l
                diff += abs(l - bgL)
                cnt++
            }
        }
        val mean = sum / cnt
        val std = sqrt(max(0.0, sum2 / cnt - mean * mean))
        if (std < 8.0 && diff / cnt < 14.0) return null

        // compara com cada modelo: pixels opacos contra a cor da peça,
        // pixels transparentes contra o fundo (distingue dama de torre etc.)
        var best: String? = null
        var bestScore = Double.MAX_VALUE
        for (t in templates) {
            var total = 0L
            for (i in 0 until N * N) {
                val tp = t.px[i]
                val ref = if ((tp ushr 24) >= 128) tp else bg
                val ap = a[i]
                val dr = red(ap) - red(ref)
                val dg = green(ap) - green(ref)
                val db = blue(ap) - blue(ref)
                total += (dr * dr + dg * dg + db * db).toLong()
            }
            val score = total.toDouble() / (N * N)
            if (score < bestScore) {
                bestScore = score
                best = t.name
            }
        }
        return best
    }
}
EOF

# ============ 7) FenBuilder.kt ============
cat > "$ROOT/src/main/java/com/xadrez/assistente/FenBuilder.kt" <<'EOF'
package com.xadrez.assistente

import android.graphics.Bitmap

object FenBuilder {
    /** Descobre quem está embaixo contando peças brancas em cada metade da tela. */
    fun detectWhiteBottom(bmp: Bitmap, board: BoardReader.Board): Boolean {
        val q = board.side / 8f
        val w = q.toInt()
        if (w < 8 || w > bmp.width || w > bmp.height) return true
        var top = 0
        var bottom = 0
        for (row in 0..7) {
            for (col in 0..7) {
                val x0 = (board.left + col * q).toInt().coerceIn(0, bmp.width - w)
                val y0 = (board.top + row * q).toInt().coerceIn(0, bmp.height - w)
                val sq = Bitmap.createBitmap(bmp, x0, y0, w, w)
                val p = PieceClassifier.classify(sq)
                if (sq !== bmp) sq.recycle()
                if (p != null && p[0] == 'w') {
                    if (row >= 4) bottom++ else top++
                }
            }
        }
        return bottom >= top
    }

    /** whiteToMove: de quem é a vez. Retorna null se a posição lida for inválida. */
    fun build(bmp: Bitmap, board: BoardReader.Board, whiteToMove: Boolean): String? {
        if (!PieceClassifier.ready()) return null
        val q = board.side / 8f
        val w = q.toInt()
        if (w < 8 || w > bmp.width || w > bmp.height) return null

        // grid[linhaFEN][colunaFEN]; linhaFEN 0 = 8ª fileira
        val grid = Array(8) { arrayOfNulls<String>(8) }
        for (fenRank in 0..7) {
            for (fenFile in 0..7) {
                val screenRow = if (board.whiteBottom) fenRank else 7 - fenRank
                val screenCol = if (board.whiteBottom) fenFile else 7 - fenFile
                val x0 = (board.left + screenCol * q).toInt().coerceIn(0, bmp.width - w)
                val y0 = (board.top + screenRow * q).toInt().coerceIn(0, bmp.height - w)
                val sq = Bitmap.createBitmap(bmp, x0, y0, w, w)
                grid[fenRank][fenFile] = PieceClassifier.classify(sq)
                if (sq !== bmp) sq.recycle()
            }
        }

        var wk = 0
        var bk = 0
        val sb = StringBuilder()
        for (r in 0..7) {
            var empty = 0
            for (f in 0..7) {
                val p = grid[r][f]
                if (p == null) {
                    empty++
                } else {
                    if (empty > 0) { sb.append(empty); empty = 0 }
                    val isWhite = p[0] == 'w'
                    val letter = p[1]
                    if (letter == 'p' && (r == 0 || r == 7)) return null   // peão na última fileira
                    if (letter == 'k') { if (isWhite) wk++ else bk++ }
                    sb.append(if (isWhite) letter.uppercaseChar() else letter.lowercaseChar())
                }
            }
            if (empty > 0) sb.append(empty)
            if (r < 7) sb.append('/')
        }
        if (wk != 1 || bk != 1) return null

        // roque só se rei e torre estiverem nas casas de origem
        val castle = StringBuilder()
        if (grid[7][4] == "wk") {
            if (grid[7][7] == "wr") castle.append('K')
            if (grid[7][0] == "wr") castle.append('Q')
        }
        if (grid[0][4] == "bk") {
            if (grid[0][7] == "br") castle.append('k')
            if (grid[0][0] == "br") castle.append('q')
        }
        val c = if (castle.isEmpty()) "-" else castle.toString()
        val turn = if (whiteToMove) "w" else "b"
        return "$sb $turn $c - 0 1"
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

    @Volatile var error: String? = null

    fun start() {
        // O binário vem empacotado como libstockfish.so e é extraído pelo Android
        // em nativeLibraryDir, o único lugar de onde o Android 10+ deixa executar.
        val bin = File(ctx.applicationInfo.nativeLibraryDir, "libstockfish.so")
        if (!bin.exists()) {
            error = "Stockfish ausente"
            return
        }
        try {
            bin.setExecutable(true)
            val p = ProcessBuilder(bin.absolutePath).redirectErrorStream(true).start()
            proc = p
            writer = BufferedWriter(OutputStreamWriter(p.outputStream))
            reader = BufferedReader(InputStreamReader(p.inputStream))
            send("uci")
            if (readUntil("uciok") == null) throw RuntimeException("sem resposta")
            send("setoption name Threads value 2")
            send("setoption name Hash value 32")
            send("isready")
            if (readUntil("readyok") == null) throw RuntimeException("sem resposta")
        } catch (e: Exception) {
            error = "falha ao iniciar"
            try { proc?.destroy() } catch (_: Exception) {}
            proc = null
            writer = null
            reader = null
        }
    }

    @Synchronized
    fun bestMove(fen: String, moveTimeMs: Int = 900): String? {
        if (proc == null) return null
        send("position fen $fen")
        send("go movetime $moveTimeMs")
        val line = readUntil("bestmove") ?: return null
        val mv = line.trim().split(" ").getOrNull(1) ?: return null
        return if (mv == "(none)" || mv == "0000") null else mv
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
                if (l.startsWith(tok)) return l
            }
        } catch (e: Exception) {
            return null
        }
    }

    fun stop() {
        send("quit")
        try { proc?.destroy() } catch (_: Exception) {}
        proc = null
    }
}
EOF

# ============ 9) MainActivity.kt ============
cat > "$ROOT/src/main/java/com/xadrez/assistente/MainActivity.kt" <<'EOF'
package com.xadrez.assistente

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.projection.MediaProjectionManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity

class MainActivity : AppCompatActivity() {

    private val notifLauncher = registerForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { }

    private val projLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { res ->
        val data: Intent? = res.data
        if (res.resultCode == Activity.RESULT_OK && data != null) {
            val i = Intent(this, OverlayService::class.java)
            i.putExtra("code", res.resultCode)
            i.putExtra("data", data)
            startForegroundService(i)
            finish()
        } else {
            Toast.makeText(this, "Permissão de captura de tela negada", Toast.LENGTH_LONG).show()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            notifLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
        }

        val layout = LinearLayout(this)
        layout.orientation = LinearLayout.VERTICAL
        layout.setPadding(40, 100, 40, 40)

        val info = TextView(this)
        info.textSize = 16f
        info.text = "1. No chess.com, ative as coordenadas DENTRO do tabuleiro.\n" +
            "2. Toque em Iniciar e autorize a captura de tela.\n" +
            "3. Abra a partida: o pop-up mostra a melhor jogada.\n\n" +
            "Pop-up: toque = reanalisar | 🔄 = trocar de quem é a vez | " +
            "arraste = mover | segure = fechar"
        layout.addView(info)

        val btn = Button(this)
        btn.text = "Iniciar Assistente"
        btn.setOnClickListener {
            if (!Settings.canDrawOverlays(this@MainActivity)) {
                Toast.makeText(this, "Permita 'Sobrepor a outros apps' e toque em Iniciar de novo", Toast.LENGTH_LONG).show()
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

import android.annotation.SuppressLint
import android.app.Activity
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
import android.hardware.display.VirtualDisplay
import android.media.Image
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.DisplayMetrics
import android.view.Gravity
import android.view.MotionEvent
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

class OverlayService : Service() {
    private var wm: WindowManager? = null
    private var overlayLayout: LinearLayout? = null
    private var overlayText: TextView? = null
    private var projection: MediaProjection? = null
    private var virtualDisplay: VirtualDisplay? = null
    private var imageReader: ImageReader? = null
    private var heldImage: Image? = null

    @Volatile private var engine: StockfishEngine? = null
    @Volatile private var lastBitmap: Bitmap? = null
    @Volatile private var swapTurn = false
    @Volatile private var dirty = false
    @Volatile private var retry = false

    private val exec = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private val busy = AtomicBoolean(false)

    private var lastFen: String? = null
    private var lastMove: String? = null
    private var started = false
    private var destroyed = false

    // Converte o último quadro capturado em Bitmap e analisa (no máximo a cada ~1s).
    private val ticker = object : Runnable {
        override fun run() {
            if (destroyed) return
            try {
                if ((dirty || retry) && !busy.get()) {
                    val img = heldImage
                    if (img != null) {
                        dirty = false
                        retry = false
                        val bmp = imageToBitmap(img)
                        lastBitmap = bmp
                        analyze(bmp)
                    }
                }
            } catch (_: Exception) {}
            main.postDelayed(this, 1000)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (started) return START_NOT_STICKY

        createChannel()
        val notif = buildNotif()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(1, notif, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION)
        } else {
            startForeground(1, notif)
        }

        // ATENÇÃO: RESULT_OK vale -1, então o valor padrão não pode ser -1
        val code = intent?.getIntExtra("code", Activity.RESULT_CANCELED) ?: Activity.RESULT_CANCELED
        val data: Intent? = getDataExtra(intent)
        if (code != Activity.RESULT_OK || data == null) {
            stopSelf()
            return START_NOT_STICKY
        }
        started = true

        wm = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        showOverlay()
        PieceClassifier.init(applicationContext)
        startProjection(code, data)

        Thread {
            val e = StockfishEngine(applicationContext)
            e.start()
            engine = e
            retry = true
        }.start()

        main.postDelayed(ticker, 1000)
        return START_NOT_STICKY
    }

    @Suppress("DEPRECATION")
    private fun getDataExtra(intent: Intent?): Intent? {
        if (intent == null) return null
        return if (Build.VERSION.SDK_INT >= 33) intent.getParcelableExtra("data", Intent::class.java)
        else intent.getParcelableExtra("data")
    }

    @Suppress("DEPRECATION")
    private fun screenSize(): Pair<Int, Int> {
        val w = wm!!
        return if (Build.VERSION.SDK_INT >= 30) {
            val b = w.currentWindowMetrics.bounds
            Pair(b.width(), b.height())
        } else {
            val m = DisplayMetrics()
            w.defaultDisplay.getRealMetrics(m)
            Pair(m.widthPixels, m.heightPixels)
        }
    }

    private fun startProjection(code: Int, data: Intent) {
        try {
            val mpm = getSystemService(Context.MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
            val p = mpm.getMediaProjection(code, data)
            projection = p
            // Android 14+ exige registrar o callback antes de criar o display virtual
            p.registerCallback(object : MediaProjection.Callback() {
                override fun onStop() {
                    main.post { stopSelf() }
                }
            }, main)

            val (w, h) = screenSize()
            val dpi = resources.displayMetrics.densityDpi
            val ir = ImageReader.newInstance(w, h, PixelFormat.RGBA_8888, 3)
            imageReader = ir
            virtualDisplay = p.createVirtualDisplay(
                "xadrez-cap", w, h, dpi,
                DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
                ir.surface, null, main
            )
            // Guarda sempre o quadro mais recente (o ImageReader só entrega quando a tela muda)
            ir.setOnImageAvailableListener({ r ->
                try {
                    val img = r.acquireLatestImage()
                    if (img != null) {
                        heldImage?.close()
                        heldImage = img
                        dirty = true
                    }
                } catch (_: Exception) {}
            }, main)
        } catch (e: Exception) {
            setText("♟️ erro na captura")
        }
    }

    private fun imageToBitmap(img: Image): Bitmap {
        val plane = img.planes[0]
        val pw = plane.rowStride / plane.pixelStride
        val full = Bitmap.createBitmap(pw, img.height, Bitmap.Config.ARGB_8888)
        full.copyPixelsFromBuffer(plane.buffer)
        if (pw == img.width) return full
        // remove o preenchimento (padding) do fim de cada linha
        val cropped = Bitmap.createBitmap(full, 0, 0, img.width, img.height)
        full.recycle()
        return cropped
    }

    private fun setText(s: String) {
        main.post { overlayText?.text = s }
    }

    private fun pretty(m: String): String {
        if (m.length < 4) return m
        val promo = if (m.length > 4) "=" + m[4].uppercaseChar() else ""
        return m.substring(0, 2) + " → " + m.substring(2, 4) + promo
    }

    private fun analyze(bmp: Bitmap) {
        if (!busy.compareAndSet(false, true)) return
        exec.execute {
            try {
                val blocks = ScreenTextReader.read(bmp)
                if (!PieceClassifier.ready()) {
                    setText("♟️ peças não baixadas")
                    return@execute
                }
                var board = BoardReader.locate(blocks, bmp.width, bmp.height)
                if (board == null) {
                    // plano B: acha pelas cores das casas e deduz o lado pelas peças
                    val byColor = BoardReader.locateByColor(bmp)
                    if (byColor != null) {
                        board = byColor.copy(whiteBottom = FenBuilder.detectWhiteBottom(bmp, byColor))
                    }
                }
                if (board == null) {
                    val l = blocks.count { it.text.length == 1 && it.text[0] in 'a'..'h' }
                    val d = blocks.count { it.text.length == 1 && it.text[0] in '1'..'8' }
                    setText("♟️ tabuleiro não encontrado (letras $l, números $d)")
                    return@execute
                }
                val whiteToMove = board.whiteBottom != swapTurn
                val fen = FenBuilder.build(bmp, board, whiteToMove)
                if (fen == null) {
                    setText("♟️ posição não reconhecida")
                    return@execute
                }
                if (fen == lastFen && lastMove != null) {
                    setText("♟️ " + lastMove)
                    return@execute
                }
                val e = engine
                if (e == null) {
                    setText("♟️ carregando motor...")
                    retry = true
                    return@execute
                }
                val err = e.error
                if (err != null) {
                    setText("♟️ motor: $err")
                    return@execute
                }
                val mv = e.bestMove(fen)
                if (mv == null) {
                    setText("♟️ sem jogada")
                } else {
                    val txt = pretty(mv)
                    lastFen = fen
                    lastMove = txt
                    setText("♟️ $txt")
                }
            } catch (ex: Exception) {
                setText("♟️ erro: " + ex.javaClass.simpleName)
            } finally {
                busy.set(false)
            }
        }
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun showOverlay() {
        val layout = LinearLayout(this)
        layout.orientation = LinearLayout.HORIZONTAL
        layout.setBackgroundColor(0xDD000000.toInt())
        layout.setPadding(40, 30, 40, 30)

        val txt = TextView(this)
        txt.text = "♟️ ... (toque)"
        txt.textSize = 20f
        txt.setTextColor(0xFFFFFFFF.toInt())
        overlayText = txt

        val btn = TextView(this)
        btn.text = "   🔄"
        btn.textSize = 24f
        btn.setTextColor(0xFFFFFFFF.toInt())

        layout.addView(txt)
        layout.addView(btn)

        val lp = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT
        )
        lp.gravity = Gravity.TOP or Gravity.START
        lp.x = 40
        lp.y = 200

        var startX = 0
        var startY = 0
        var touchX = 0f
        var touchY = 0f
        var downAt = 0L
        var moved = false

        layout.setOnTouchListener { _, ev ->
            when (ev.action) {
                MotionEvent.ACTION_DOWN -> {
                    startX = lp.x
                    startY = lp.y
                    touchX = ev.rawX
                    touchY = ev.rawY
                    downAt = System.currentTimeMillis()
                    moved = false
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = (ev.rawX - touchX).toInt()
                    val dy = (ev.rawY - touchY).toInt()
                    if (Math.abs(dx) > 15 || Math.abs(dy) > 15) moved = true
                    if (moved) {
                        lp.x = startX + dx
                        lp.y = startY + dy
                        wm?.updateViewLayout(layout, lp)
                    }
                    true
                }
                MotionEvent.ACTION_UP -> {
                    if (!moved) {
                        if (System.currentTimeMillis() - downAt > 900) {
                            stopSelf()                       // toque longo fecha o assistente
                        } else {
                            if (ev.x >= btn.left) swapTurn = !swapTurn
                            lastFen = null                   // força recalcular
                            val b = lastBitmap
                            if (b != null) analyze(b) else retry = true
                        }
                    }
                    true
                }
                else -> false
            }
        }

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
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, "ov")
                .setContentTitle("Xadrez Assistente")
                .setContentText("Ativo")
                .setSmallIcon(android.R.drawable.ic_menu_info_details)
                .build()
        } else {
            Notification.Builder(this)
                .setContentTitle("Xadrez Assistente")
                .setContentText("Ativo")
                .setSmallIcon(android.R.drawable.ic_menu_info_details)
                .build()
        }
    }

    override fun onDestroy() {
        if (destroyed) { super.onDestroy(); return }
        destroyed = true
        super.onDestroy()
        main.removeCallbacksAndMessages(null)
        try { heldImage?.close() } catch (_: Exception) {}
        try { virtualDisplay?.release() } catch (_: Exception) {}
        try { imageReader?.close() } catch (_: Exception) {}
        try { projection?.stop() } catch (_: Exception) {}
        try { engine?.stop() } catch (_: Exception) {}
        try { overlayLayout?.let { wm?.removeView(it) } } catch (_: Exception) {}
        exec.shutdownNow()
        ScreenTextReader.close()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
EOF

# ============ 11) BUILD ============
if [ ! -f gradlew ]; then
    gradle wrapper --gradle-version 8.2
fi
chmod +x gradlew
./gradlew assembleDebug --no-daemon
cp "$ROOT/build/outputs/apk/debug/app-debug.apk" ./XadrezAssistente.apk
echo "==> APK gerado: XadrezAssistente.apk"
