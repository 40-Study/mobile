package dev.shtanko.flutter_bloc_app_template

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createPushChannel()
    }

    // Kênh thông báo cho push FCM. Backend gửi channel_id "fortex_default"
    // (internal/push/fcm.go); độ ưu tiên cao để hiện banner. Tạo lại khi đã có
    // thì không đổi gì.
    private fun createPushChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            PUSH_CHANNEL_ID,
            "Thông báo",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Nhắc lịch học, bài tập, tin nhắn và thông báo khác"
        }
        getSystemService(NotificationManager::class.java)?.createNotificationChannel(channel)
    }

    private companion object {
        const val PUSH_CHANNEL_ID = "fortex_default"
    }
}
