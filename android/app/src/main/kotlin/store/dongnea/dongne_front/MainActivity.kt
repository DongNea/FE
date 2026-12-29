package store.dongnea.dongne_front

import android.net.Uri
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.Text
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.korean.KoreanTextRecognizerOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.math.abs
import kotlin.math.min

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // 영수증 글자 인식. iOS 의 ReceiptOCR 과 같은 채널이고, 사진은 기기 밖으로 나가지 않는다.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dongne/ocr").setMethodCallHandler { call, result ->
            val path = call.arguments as? String
            if (call.method != "recognize" || path == null) {
                result.notImplemented()
            } else {
                recognize(path, result)
            }
        }
    }

    private fun recognize(path: String, result: MethodChannel.Result) {
        val image = try {
            // 사진의 회전 정보(EXIF)까지 반영해서 읽는다.
            InputImage.fromFilePath(this, Uri.fromFile(File(path)))
        } catch (e: Exception) {
            result.error("image", "사진을 열지 못했어요", null)
            return
        }
        val recognizer = TextRecognition.getClient(KoreanTextRecognizerOptions.Builder().build())
        recognizer.process(image)
            .addOnSuccessListener { text -> result.success(rows(text)) }
            .addOnFailureListener { result.error("mlkit", "글자를 읽지 못했어요", null) }
            .addOnCompleteListener { recognizer.close() }
    }

    private class Row(val y: Int, val height: Int, val parts: MutableList<Pair<Int, String>>)

    /** 영수증은 '합계'와 금액이 떨어져 있어서, 같은 높이의 글자를 한 줄로 합친다. */
    private fun rows(text: Text): List<String> {
        val lines = text.textBlocks
            .flatMap { it.lines }
            .mapNotNull { line -> line.boundingBox?.let { it to line.text } }
            .sortedBy { it.first.centerY() }
        val rows = mutableListOf<Row>()
        for ((box, value) in lines) {
            val last = rows.lastOrNull()
            if (last != null && abs(last.y - box.centerY()) < min(last.height, box.height()) * 0.6) {
                last.parts.add(box.left to value)
            } else {
                rows.add(Row(box.centerY(), box.height(), mutableListOf(box.left to value)))
            }
        }
        return rows.map { row -> row.parts.sortedBy { it.first }.joinToString(" ") { it.second } }
    }
}
