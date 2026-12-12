package com.bomoko.mail

import android.Manifest
import android.accounts.AccountManager
import android.content.pm.PackageManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.bomoko.mail/accounts"
    private val PERMISSION_REQUEST_CODE = 4242
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getEmailAccounts" -> {
                    if (hasPermission()) {
                        result.success(readAccounts())
                    } else {
                        pendingResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.GET_ACCOUNTS),
                            PERMISSION_REQUEST_CODE
                        )
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun hasPermission(): Boolean {
        return ContextCompat.checkSelfPermission(
            this, Manifest.permission.GET_ACCOUNTS
        ) == PackageManager.PERMISSION_GRANTED
    }

    // Lit les comptes synchronisés sur l'appareil et ne garde que ceux qui
    // ressemblent à une adresse email, en retournant au plus les 5 derniers
    // de la liste renvoyée par le système (AccountManager ne fournit pas de
    // date d'ajout, donc il n'existe pas de vrai "5 derniers" chronologique).
    private fun readAccounts(): List<String> {
        val am = AccountManager.get(this)
        val emails = am.accounts
            .map { it.name }
            .filter { it.contains("@") }
            .distinct()
        return if (emails.size > 5) emails.takeLast(5) else emails
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        if (requestCode == PERMISSION_REQUEST_CODE) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            if (granted) {
                pendingResult?.success(readAccounts())
            } else {
                pendingResult?.error("PERMISSION_DENIED", "Permission GET_ACCOUNTS refusée", null)
            }
            pendingResult = null
        } else {
            super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        }
    }
}
