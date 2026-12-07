package mx.recetascosteos.recetas_costeos_mx

import android.app.Activity
import android.content.Intent
import android.content.ContentValues
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import android.graphics.Paint
import android.graphics.pdf.PdfDocument
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private lateinit var db: SQLiteOpenHelper
    private var pending: MethodChannel.Result? = null
    private var exportText = ""
    private var pdf = false
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        db = object : SQLiteOpenHelper(this, "recetas.db", null, 1) {
            override fun onCreate(database: SQLiteDatabase) {
                database.execSQL("CREATE TABLE app_state (id INTEGER PRIMARY KEY CHECK(id=1), revision INTEGER NOT NULL, body TEXT NOT NULL)")
            }
            override fun onUpgrade(database: SQLiteDatabase, old: Int, new: Int) {
                throw IllegalStateException("Migración no disponible; se conserva la base")
            }
        }
        MethodChannel(engine.dartExecutor.binaryMessenger, "mx.recetascosteos/local").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "load" -> db.readableDatabase.rawQuery("SELECT body FROM app_state WHERE id=1", null).use { c ->
                        result.success(if (c.moveToFirst()) c.getString(0) else null)
                    }
                    "save" -> {
                        val body = call.argument<String>("data")!!
                        val expected = call.argument<Int>("expected")!!
                        val obj = JSONObject(body)
                        require(obj.getInt("schema") == 1 && obj.getInt("revision") == expected + 1)
                        val database = db.writableDatabase
                        database.beginTransaction()
                        try {
                            val revision = database.rawQuery("SELECT revision FROM app_state WHERE id=1", null).use { c -> if(c.moveToFirst()) c.getInt(0) else 0 }
                            require(revision == expected) { "Conflicto de revisión; vuelve a abrir la aplicación" }
                            val values = ContentValues().apply { put("id",1); put("revision",expected+1); put("body",body) }
                            check(database.insertWithOnConflict("app_state",null,values,SQLiteDatabase.CONFLICT_REPLACE) != -1L) { "No se pudo guardar la transacción" }
                            database.setTransactionSuccessful()
                        } finally { database.endTransaction() }
                        result.success(null)
                    }
                    "export", "pdf" -> {
                        require(pending == null) { "Hay un selector de archivos abierto" }
                        pending = result; exportText = call.argument<String>("text")!!; pdf = call.method == "pdf"
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = if(pdf) "application/pdf" else call.argument<String>("mime") ?: "text/plain"
                            putExtra(Intent.EXTRA_TITLE,call.argument<String>("name"))
                        }
                        startActivityForResult(intent, 40)
                    }
                    "import" -> {
                        require(pending == null) { "Hay un selector de archivos abierto" }
                        pending = result
                        startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE); type = "*/*"
                        },41)
                    }
                    else -> result.notImplemented()
                }
            } catch(e: Exception) { result.error("LOCAL_ERROR", e.message, null) }
        }
    }
    @Deprecated("Android activity result compatibility")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode,resultCode,data)
        if(requestCode != 40 && requestCode != 41) return
        val result = pending ?: return
        pending = null
        if(resultCode != Activity.RESULT_OK || data?.data == null) { result.success(null); return }
        try {
            val uri = data.data!!
            if(requestCode == 41) {
                val raw = contentResolver.openInputStream(uri)!!.use { input ->
                    val bytes = ByteArrayOutputStream()
                    val buffer = ByteArray(8192)
                    while (true) {
                        val count = input.read(buffer)
                        if (count < 0) break
                        bytes.write(buffer,0,count)
                        require(bytes.size() <= 5_000_000) { "Archivo mayor a 5 MB; no se modificó la base" }
                    }
                    bytes.toByteArray()
                }
                require(raw.size <= 5_000_000) { "Archivo mayor a 5 MB; no se modificó la base" }
                result.success(raw.toString(Charsets.UTF_8))
            } else {
                contentResolver.openOutputStream(uri)!!.use { output ->
                    if(!pdf) output.write(exportText.toByteArray(Charsets.UTF_8))
                    else {
                        val document = PdfDocument()
                        val paint = Paint().apply { textSize = 11f; isAntiAlias = true }
                        val lines = exportText.lines().flatMap { it.chunked(85).ifEmpty { listOf("") } }
                        lines.chunked(48).forEachIndexed { index, pageLines ->
                            val page = document.startPage(PdfDocument.PageInfo.Builder(595,842,index+1).create())
                            pageLines.forEachIndexed { row, line -> page.canvas.drawText(line,35f,45f+row*15f,paint) }
                            document.finishPage(page)
                        }
                        document.writeTo(output); document.close()
                    }
                }
                result.success(true)
            }
        } catch(e: Exception) { result.error("FILE_ERROR",e.message,null) }
    }
}
