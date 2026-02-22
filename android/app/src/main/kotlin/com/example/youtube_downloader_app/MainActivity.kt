package com.example.youtube_downloader_app

import io.flutter.embedding.android.FlutterActivity
import android.os.Bundle
import android.content.ClipboardManager
import android.content.Context
import android.util.Log
import androidx.annotation.NonNull
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.os.Handler
import android.os.Looper
import android.app.Activity
import android.content.Intent
import android.widget.Toast

class MainActivity : FlutterActivity() {
    private val CHANNEL = "youtube_downloader_app/startup"
    private val TAG = "MainActivity"
    private var errorMessages = mutableListOf<String>()
    private var startupTasksCompleted = 0
    private var totalStartupTasks = 4 // Adjust based on actual number of tasks
    private var isExiting = false
    private var hasPython = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        Log.d(TAG, "MainActivity onCreate called")
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
                when (call.method) {
                    "reportStartupError" -> {
                        val errorMessage = call.argument<String>("error") ?: "Unknown error"
                        Log.e(TAG, "Startup error reported: $errorMessage")
                        addError(errorMessage)
                        result.success(null)
                    }
                    "startupTaskCompleted" -> {
                        Log.d(TAG, "Startup task completed")
                        startupTasksCompleted++
                        checkIfAllTasksCompleted()
                        result.success(null)
                    }
                    "setTotalStartupTasks" -> {
                        val count = call.argument<Int>("count") ?: 4
                        totalStartupTasks = count
                        Log.d(TAG, "Total startup tasks set to: $totalStartupTasks")
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
        }
        
        // Start initialization process
        startInitialization()
    }

    private fun startInitialization() {
        Log.d(TAG, "Starting initialization process")
        
        // Check for Python availability
        checkPythonAvailability()
        
        // Load all libraries and binaries
        loadLibrariesAndBinaries()
        
        // Wait for all events (this would be coordinated with Flutter)
        waitForEvents()
    }

    private fun checkPythonAvailability() {
        Log.d(TAG, "Checking Python availability")
        
        Thread {
            try {
                val runtime = Runtime.getRuntime()
                
                // Check for python3
                var process = runtime.exec(arrayOf("sh", "-c", "which python3"))
                val exitCode1 = process.waitFor()
                hasPython = exitCode1 == 0
                
                if (!hasPython) {
                    // Check for python
                    process = runtime.exec(arrayOf("sh", "-c", "which python"))
                    val exitCode2 = process.waitFor()
                    hasPython = exitCode2 == 0
                }
                
                Log.d(TAG, "Python availability: $hasPython")
                
                // Run on UI thread to update UI if needed
                runOnUiThread {
                    startupTasksCompleted++
                    checkIfAllTasksCompleted()
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error checking Python availability: ${e.message}")
                runOnUiThread {
                    addError("Python check failed: ${e.message}")
                    startupTasksCompleted++
                    checkIfAllTasksCompleted()
                }
            }
        }.start()
    }

    private fun loadLibrariesAndBinaries() {
        Log.d(TAG, "Loading libraries and binaries")
        
        // Simulate loading libraries and binaries
        Handler(Looper.getMainLooper()).postDelayed({
            Log.d(TAG, "Libraries and binaries loaded")
            startupTasksCompleted++
            checkIfAllTasksCompleted()
        }, 1000)
    }

    private fun waitForEvents() {
        Log.d(TAG, "Waiting for all events")
        
        // In a real implementation, this would coordinate with Flutter
        // to ensure all async operations complete
        Handler(Looper.getMainLooper()).postDelayed({
            Log.d(TAG, "Event waiting completed")
            startupTasksCompleted++
            checkIfAllTasksCompleted()
        }, 2000)
    }

    private fun addError(errorMessage: String) {
        synchronized(errorMessages) {
            errorMessages.add(errorMessage)
            Log.e(TAG, "Error added: $errorMessage. Total errors: ${errorMessages.size}")
        }
    }

    private fun checkIfAllTasksCompleted() {
        Log.d(TAG, "Checking if all tasks completed. Completed: $startupTasksCompleted/$totalStartupTasks")
        
        if (startupTasksCompleted >= totalStartupTasks && !isExiting) {
            isExiting = true
            handleStartupCompletion()
        }
    }

    private fun handleStartupCompletion() {
        Log.d(TAG, "Handling startup completion")
        
        synchronized(errorMessages) {
            if (errorMessages.isNotEmpty()) {
                Log.e(TAG, "Errors occurred during startup. Count: ${errorMessages.size}")
                combineErrorsAndExit()
            } else {
                Log.d(TAG, "Startup completed successfully")
                // Continue normal app operation
                showToast("App initialized successfully")
            }
        }
    }

    private fun combineErrorsAndExit() {
        Log.e(TAG, "Combining errors and preparing to exit")
        
        val combinedError = errorMessages.joinToString("\n\n") { it }
        val errorReport = "App Startup Errors:\n\n$combinedError\n\nTimestamp: ${java.util.Date()}\nPython Available: $hasPython"
        
        // Copy to clipboard
        copyToClipboard(errorReport)
        
        // Show a toast message
        showToast("App startup failed. Error details copied to clipboard.")
        
        // Exit the app after a short delay to allow clipboard copy and toast to show
        Handler(Looper.getMainLooper()).postDelayed({
            Log.d(TAG, "Exiting app")
            finishAffinity()
            System.exit(0)
        }, 3000)
    }

    private fun copyToClipboard(text: String) {
        Log.d(TAG, "Copying error report to clipboard")
        
        try {
            val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
            val clip = android.content.ClipData.newPlainText("App Startup Errors", text)
            clipboard.setPrimaryClip(clip)
            Log.d(TAG, "Error report copied to clipboard successfully")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to copy to clipboard: ${e.message}")
        }
    }
    
    private fun showToast(message: String) {
        runOnUiThread {
            Toast.makeText(this, message, Toast.LENGTH_LONG).show()
        }
    }
}
