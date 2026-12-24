package dev.kowalinski.domownik

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    /**
     * Android starts a closed app again with the intent that opened it first: from the list of recent apps, or after
     * the system ended the process. A share or a link ("add milk") was handled back then and must not come in twice, so
     * the plugins and the router get a plain start instead. A new share or link still arrives in [onNewIntent].
     */
    override fun onCreate(savedInstanceState: Bundle?) {
        val launch: Intent? = intent
        val fromHistory = launch != null && (launch.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0
        if (fromHistory || savedInstanceState != null) {
            intent = Intent(Intent.ACTION_MAIN)
                .addCategory(Intent.CATEGORY_LAUNCHER)
                .setClass(this, MainActivity::class.java)
        }
        super.onCreate(savedInstanceState)
    }
}
