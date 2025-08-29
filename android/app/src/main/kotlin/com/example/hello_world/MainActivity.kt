package com.example.hello_world

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.hello_world/auth"
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        println("🚀 MainActivity.onCreate called")
        handleIntent(intent)
    }
    
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        println("🔄 MainActivity.onNewIntent called: ${intent.data}")
        setIntent(intent)
        handleIntent(intent)
    }
    
    override fun onResume() {
        super.onResume()
        println("📱 MainActivity.onResume called")
        // Set up method channel communication with Flutter
        flutterEngine?.dartExecutor?.binaryMessenger?.let { binaryMessenger ->
            MethodChannel(binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
                // Handle method calls from Flutter if needed
                result.notImplemented()
            }
        }
    }
    
    private fun handleIntent(intent: Intent?) {
        if (intent?.action == Intent.ACTION_VIEW && intent.data != null) {
            val uri = intent.data
            println("🔗 Deep link received: $uri")
            
            if (uri?.scheme == "com.example.hello-world" && uri.host == "callback") {
                println("✅ Auth0 callback detected - letting SDK handle it natively")
                
                // Give SDK time to process, then notify Flutter to check auth state
                Thread {
                    try {
                        Thread.sleep(3000) // Wait 3 seconds for SDK processing
                        flutterEngine?.dartExecutor?.binaryMessenger?.let { binaryMessenger ->
                            MethodChannel(binaryMessenger, CHANNEL).invokeMethod("authCallbackComplete", null)
                            println("📤 Auth callback completion signal sent to Flutter")
                        }
                    } catch (e: Exception) {
                        println("❌ Error sending callback completion signal: $e")
                    }
                }.start()
            }
        }
    }
}
